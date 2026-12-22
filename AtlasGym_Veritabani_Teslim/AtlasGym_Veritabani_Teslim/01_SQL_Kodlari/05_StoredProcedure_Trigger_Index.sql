/* =====================================================================
   ATLAS GYM - 05_StoredProcedure_Trigger_Index.sql
   Açıklama: MBLP103 Final Ödevi Bölüm 7 (Bonus Görevler):
             - 4 adet Nonclustered/Unique Index
             - 2 adet View (Görünüm)
             - 2 adet Trigger (Otomatik stok düşme/log ve kademeli silme/log)
             - 3 adet Stored Procedure (Üye ekleme, sipariş oluşturma, rapor)
             - Tüm nesnelerin çalışan test senaryoları
   ===================================================================== */

USE AtlasGymDB;
GO

/* =====================================================================
   7.1. INDEX TANIMLAMALARI (Sorgu Performans Optimizasyonu)
   ===================================================================== */

-- 1) Üye aramalarında ve e-posta girişinde hızlandırma
CREATE NONCLUSTERED INDEX IX_Uyeler_Hedef_AktifMi
ON dbo.Uyeler (Hedef, AktifMi)
INCLUDE (Ad, Soyad, Eposta, Telefon);
GO

-- 2) Ürün mağazasında kategori ve fiyata göre filtreleme hızlandırması
CREATE NONCLUSTERED INDEX IX_Urunler_KategoriID_Fiyat
ON dbo.Urunler (KategoriID, Fiyat)
INCLUDE (UrunAdi, Aroma, StokMiktari, OneCikanMi);
GO

-- 3) Süresi yaklaşan aktif üyelikleri hızlı bulmak için
CREATE NONCLUSTERED INDEX IX_UyelikKayitlari_Durum_BitisTarihi
ON dbo.UyelikKayitlari (Durum, BitisTarihi)
INCLUDE (UyeID, PaketID, AntrenorID);
GO

-- 4) Üyenin sipariş geçmişi sorgularını hızlandırmak için
CREATE NONCLUSTERED INDEX IX_Siparisler_UyeID_SiparisTarihi
ON dbo.Siparisler (UyeID, SiparisTarihi DESC)
INCLUDE (ToplamTutar, SiparisDurumu);
GO

/* =====================================================================
   7.2. VIEW TANIMLAMALARI (Ekstra Bonus - Raporlama Kolaylığı)
   ===================================================================== */

-- Aktif üyelikleri ve kalan gün sayısını tek noktadan gösteren görünüm
CREATE OR ALTER VIEW dbo.vw_AktifUyelikler
AS
SELECT
    uk.KayitID,
    u.UyeID,
    CONCAT(u.Ad, N' ', u.Soyad) AS UyeAdSoyad,
    u.Telefon,
    up.PaketAdi,
    up.SupplementIndirimOrani,
    ISNULL(CONCAT(a.Ad, N' ', a.Soyad), N'Atanmadı') AS AntrenorAdSoyad,
    uk.BaslangicTarihi,
    uk.BitisTarihi,
    DATEDIFF(DAY, CAST(GETDATE() AS DATE), uk.BitisTarihi) AS KalanGun,
    uk.OdenenTutar,
    uk.OdemeYontemi
FROM dbo.UyelikKayitlari uk
INNER JOIN dbo.Uyeler u ON uk.UyeID = u.UyeID
INNER JOIN dbo.UyelikPaketleri up ON uk.PaketID = up.PaketID
LEFT JOIN dbo.Antrenorler a ON uk.AntrenorID = a.AntrenorID
WHERE uk.Durum = N'Aktif';
GO

-- Ürün bazlı satış özeti görünümü
CREATE OR ALTER VIEW dbo.vw_UrunSatisOzeti
AS
SELECT
    u.UrunID,
    k.KategoriAdi,
    u.UrunAdi,
    u.Fiyat AS GuncelBirimFiyat,
    u.StokMiktari AS KalanStok,
    ISNULL(SUM(sd.Adet), 0) AS SatilanAdet,
    ISNULL(SUM(sd.SatirToplami), 0.00) AS BrutSatisTutari
FROM dbo.Urunler u
INNER JOIN dbo.Kategoriler k ON u.KategoriID = k.KategoriID
LEFT JOIN dbo.SiparisDetay sd ON u.UrunID = sd.UrunID
GROUP BY u.UrunID, k.KategoriAdi, u.UrunAdi, u.Fiyat, u.StokMiktari;
GO

/* =====================================================================
   7.3. TRIGGER TANIMLAMALARI
   ===================================================================== */

-- Trigger 1: Bir sipariş detayı eklendiğinde ürün stoğunu kontrol edip
--            otomatik azaltan ve IslemLoglari tablosuna kayıt atan trigger.
CREATE OR ALTER TRIGGER dbo.trg_SiparisDetay_StokDus
ON dbo.SiparisDetay
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    -- Yetersiz stok kontrolü
    IF EXISTS (
        SELECT 1
        FROM dbo.Urunler u
        INNER JOIN (
            SELECT UrunID, SUM(Adet) AS ToplamAdet
            FROM inserted
            GROUP BY UrunID
        ) i ON u.UrunID = i.UrunID
        WHERE u.StokMiktari < i.ToplamAdet
    )
    BEGIN
        RAISERROR(N'Yetersiz stok! Sipariş detayı eklenemedi.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END

    -- Stok miktarını otomatik düş
    UPDATE u
    SET u.StokMiktari = u.StokMiktari - i.ToplamAdet
    FROM dbo.Urunler u
    INNER JOIN (
        SELECT UrunID, SUM(Adet) AS ToplamAdet
        FROM inserted
        GROUP BY UrunID
    ) i ON u.UrunID = i.UrunID;

    -- Denetim logu yaz
    INSERT INTO dbo.IslemLoglari (TabloAdi, IslemTipi, KayitID, Aciklama)
    SELECT
        N'SiparisDetay',
        N'INSERT',
        i.DetayID,
        CONCAT(N'Sipariş #', i.SiparisID, N' kapsamında UrunID=', i.UrunID, N' ürününden ', i.Adet, N' adet stoktan düşüldü.')
    FROM inserted i;
END;
GO

-- Trigger 2: Bir üye silinmek istendiğinde ilişkili tüm kayıtlarını
--            (SiparisDetay, Siparisler, UyelikKayitlari, IletisimMesajlari)
--            otomatik temizleyip IslemLoglari tablosuna silme logu yazan Trigger.
--            (Ödev örneğindeki "silinme durumunda ilişkili kayıtları otomatik sil" senaryosu!)
CREATE OR ALTER TRIGGER dbo.trg_Uyeler_SilmeLogVeTemizlik
ON dbo.Uyeler
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    -- 1. Üyeye ait sipariş detaylarını sil
    DELETE sd
    FROM dbo.SiparisDetay sd
    INNER JOIN dbo.Siparisler s ON sd.SiparisID = s.SiparisID
    INNER JOIN deleted d ON s.UyeID = d.UyeID;

    -- 2. Üyeye ait siparişleri sil
    DELETE s
    FROM dbo.Siparisler s
    INNER JOIN deleted d ON s.UyeID = d.UyeID;

    -- 3. Üyeye ait üyelik kayıtlarını sil
    DELETE uk
    FROM dbo.UyelikKayitlari uk
    INNER JOIN deleted d ON uk.UyeID = d.UyeID;

    -- 4. İletişim mesajlarındaki UyeID bağlantısını kopar (mesaj geçmişi korunsun)
    UPDATE im
    SET im.UyeID = NULL
    FROM dbo.IletisimMesajlari im
    INNER JOIN deleted d ON im.UyeID = d.UyeID;

    -- 5. Denetim loguna silinen üyeyi kaydet
    INSERT INTO dbo.IslemLoglari (TabloAdi, IslemTipi, KayitID, Aciklama)
    SELECT
        N'Uyeler',
        N'DELETE',
        d.UyeID,
        CONCAT(N'Üye silindi (ilişkili kayıtları otomatik temizlendi): ', d.Ad, N' ', d.Soyad, N' (', d.Eposta, N')')
    FROM deleted d;

    -- 6. Son olarak üye kaydını sil
    DELETE u
    FROM dbo.Uyeler u
    INNER JOIN deleted d ON u.UyeID = d.UyeID;
END;
GO

/* =====================================================================
   7.4. STORED PROCEDURE TANIMLAMALARI
   ===================================================================== */

-- Stored Procedure 1: Yeni üye + üyelik kaydını tek Transaction içinde ekler.
-- Paket süresi ve fiyatı UyelikPaketleri tablosundan otomatik çekilir.
CREATE OR ALTER PROCEDURE dbo.sp_YeniUyeVeKayitEkle
    @Ad           NVARCHAR(40),
    @Soyad        NVARCHAR(40),
    @Eposta       NVARCHAR(100),
    @Telefon      NVARCHAR(20),
    @DogumTarihi  DATE,
    @Cinsiyet     CHAR(1),
    @Hedef        NVARCHAR(30),
    @PaketID      INT,
    @AntrenorID   INT = NULL,
    @OdemeYontemi NVARCHAR(20) = N'Kart',
    @EkNot        NVARCHAR(250) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @SureGun INT, @Fiyat DECIMAL(10,2), @YeniUyeID INT, @Baslangic DATE, @Bitis DATE;

        SELECT @SureGun = SureGun, @Fiyat = Fiyat
        FROM dbo.UyelikPaketleri
        WHERE PaketID = @PaketID AND AktifMi = 1;

        IF @SureGun IS NULL
        BEGIN
            THROW 50001, N'Belirtilen üyelik paketi bulunamadı veya aktif değil.', 1;
        END

        SET @Baslangic = CAST(GETDATE() AS DATE);
        SET @Bitis = DATEADD(DAY, @SureGun, @Baslangic);

        INSERT INTO dbo.Uyeler (Ad, Soyad, Eposta, Telefon, DogumTarihi, Cinsiyet, Hedef, EkNot, KvkkOnay)
        VALUES (@Ad, @Soyad, @Eposta, @Telefon, @DogumTarihi, @Cinsiyet, @Hedef, @EkNot, 1);

        SET @YeniUyeID = SCOPE_IDENTITY();

        INSERT INTO dbo.UyelikKayitlari (UyeID, PaketID, AntrenorID, BaslangicTarihi, BitisTarihi, OdenenTutar, OdemeYontemi, Durum)
        VALUES (@YeniUyeID, @PaketID, @AntrenorID, @Baslangic, @Bitis, @Fiyat, @OdemeYontemi, N'Aktif');

        INSERT INTO dbo.IslemLoglari (TabloAdi, IslemTipi, KayitID, Aciklama)
        VALUES (N'Uyeler', N'INSERT', @YeniUyeID, CONCAT(N'SP ile yeni üye ve paket kaydı eklendi: ', @Ad, N' ', @Soyad));

        COMMIT TRANSACTION;

        SELECT
            @YeniUyeID AS YeniUyeID,
            CONCAT(@Ad, N' ', @Soyad) AS AdSoyad,
            @Baslangic AS BaslangicTarihi,
            @Bitis AS BitisTarihi,
            @Fiyat AS OdenenTutar,
            N'Başarıyla kaydedildi.' AS Sonuc;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-- Stored Procedure 2: Üyeye supplement siparişi oluşturur, aktif paketindeki
-- indirim oranını otomatik uygular (stok düşme işini Trigger otomatik yapar!).
CREATE OR ALTER PROCEDURE dbo.sp_SiparisOlustur
    @UyeID        INT,
    @UrunID       INT,
    @Adet         INT,
    @OdemeYontemi NVARCHAR(20) = N'Kart'
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @Indirim DECIMAL(5,2) = 0;
        DECLARE @BirimFiyat DECIMAL(10,2);
        DECLARE @AraToplam DECIMAL(10,2);
        DECLARE @ToplamTutar DECIMAL(10,2);
        DECLARE @YeniSiparisID INT;

        SELECT @BirimFiyat = Fiyat
        FROM dbo.Urunler
        WHERE UrunID = @UrunID AND AktifMi = 1;

        IF @BirimFiyat IS NULL
            THROW 50002, N'Ürün bulunamadı veya satışa kapalı.', 1;

        SELECT TOP 1 @Indirim = up.SupplementIndirimOrani
        FROM dbo.UyelikKayitlari uk
        INNER JOIN dbo.UyelikPaketleri up ON uk.PaketID = up.PaketID
        WHERE uk.UyeID = @UyeID AND uk.Durum = N'Aktif'
        ORDER BY up.SupplementIndirimOrani DESC;

        SET @AraToplam = @BirimFiyat * @Adet;
        SET @ToplamTutar = ROUND(@AraToplam * (1.0 - @Indirim / 100.0), 2);

        INSERT INTO dbo.Siparisler (UyeID, AraToplam, IndirimOrani, ToplamTutar, OdemeYontemi, SiparisDurumu)
        VALUES (@UyeID, @AraToplam, @Indirim, @ToplamTutar, @OdemeYontemi, N'Teslim Edildi');

        SET @YeniSiparisID = SCOPE_IDENTITY();

        INSERT INTO dbo.SiparisDetay (SiparisID, UrunID, Adet, BirimFiyat, SatirToplami)
        VALUES (@YeniSiparisID, @UrunID, @Adet, @BirimFiyat, @AraToplam);

        COMMIT TRANSACTION;

        SELECT
            @YeniSiparisID AS SiparisID,
            @AraToplam AS AraToplam,
            @Indirim AS UygulananIndirimYuzde,
            @ToplamTutar AS OdenecekTutar,
            N'Sipariş oluşturuldu ve stok trigger ile düşüldü.' AS Sonuc;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-- Stored Procedure 3: Tek bir üyenin özet durum raporunu getirir.
CREATE OR ALTER PROCEDURE dbo.sp_UyeDurumRaporu
    @UyeID INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        u.UyeID,
        CONCAT(u.Ad, N' ', u.Soyad) AS UyeAdSoyad,
        u.Eposta,
        u.Hedef,
        DATEDIFF(YEAR, u.DogumTarihi, GETDATE()) AS Yas,
        (SELECT COUNT(*) FROM dbo.UyelikKayitlari WHERE UyeID = u.UyeID) AS ToplamUyelikSayisi,
        (SELECT ISNULL(SUM(OdenenTutar), 0) FROM dbo.UyelikKayitlari WHERE UyeID = u.UyeID) AS ToplamUyelikOdemesi,
        (SELECT COUNT(*) FROM dbo.Siparisler WHERE UyeID = u.UyeID) AS ToplamSiparisSayisi,
        (SELECT ISNULL(SUM(ToplamTutar), 0) FROM dbo.Siparisler WHERE UyeID = u.UyeID) AS ToplamMagazaHarcamasi
    FROM dbo.Uyeler u
    WHERE u.UyeID = @UyeID;
END;
GO

/* =====================================================================
   7.5. TEST SENARYOLARI (SP, TRIGGER, VIEW)
   Not: Ana verileri temiz tutmak için testler TRANSACTION içinde veya
        geçici test kaydı oluşturup silerek doğrulanır.
   ===================================================================== */

-- Test 1: View sorguları
SELECT TOP 5 * FROM dbo.vw_AktifUyelikler ORDER BY KalanGun ASC;
SELECT TOP 5 * FROM dbo.vw_UrunSatisOzeti ORDER BY BrutSatisTutari DESC;
GO

-- Test 2: Stored Procedure - Üye durum raporu
EXEC dbo.sp_UyeDurumRaporu @UyeID = 1;
GO

-- Test 3: Stored Procedure + Trigger'lar (ROLLBACK ile temiz demo)
BEGIN TRANSACTION;
    -- Yeni üye ekle (sp_YeniUyeVeKayitEkle)
    EXEC dbo.sp_YeniUyeVeKayitEkle
        @Ad = N'Caner',
        @Soyad = N'Testoğlu',
        @Eposta = N'caner.test@ornek.com',
        @Telefon = N'0539 999 8877',
        @DogumTarihi = '2002-05-10',
        @Cinsiyet = 'E',
        @Hedef = N'Kas kazanmak',
        @PaketID = 2,
        @AntrenorID = 1;

    DECLARE @TestUyeID INT = (SELECT UyeID FROM dbo.Uyeler WHERE Eposta = N'caner.test@ornek.com');

    -- Stok düşme öncesi Whey Protein stoğu
    SELECT StokMiktari AS SiparisOncesiWheyStok FROM dbo.Urunler WHERE UrunID = 1;

    -- Sipariş oluştur (indirim %10 otomatik, stok Trigger ile -2 düşer)
    EXEC dbo.sp_SiparisOlustur @UyeID = @TestUyeID, @UrunID = 1, @Adet = 2, @OdemeYontemi = N'Kart';

    SELECT StokMiktari AS SiparisSonrasiWheyStok FROM dbo.Urunler WHERE UrunID = 1;

    -- Silme Trigger testi (ilişkili tüm sipariş/üyelik kayıtlarını temizler ve loglar)
    DELETE FROM dbo.Uyeler WHERE UyeID = @TestUyeID;

    SELECT TOP 5 LogID, TabloAdi, IslemTipi, Aciklama
    FROM dbo.IslemLoglari
    ORDER BY LogID DESC;
ROLLBACK TRANSACTION;
GO

PRINT N'Tüm Index, View, Trigger ve Stored Procedure nesneleri başarıyla oluşturuldu ve test edildi.';
GO
