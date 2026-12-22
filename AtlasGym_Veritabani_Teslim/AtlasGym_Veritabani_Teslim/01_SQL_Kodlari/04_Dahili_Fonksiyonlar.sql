/* =====================================================================
   ATLAS GYM - 04_Dahili_Fonksiyonlar.sql
   Açıklama: MBLP103 Final Ödevi Bölüm 6 kapsamında MSSQL dahili fonksiyonları:
             - String Fonksiyonları : CONCAT, LEFT, UPPER (+ LEN, LOWER, REPLACE)
             - Tarih Fonksiyonları  : GETDATE(), DATEDIFF (+ DATEADD, YEAR, MONTH)
             - Matematik/Toplama    : AVG, SUM, COUNT (+ MIN, MAX, ROUND)
   ===================================================================== */

USE AtlasGymDB;
GO

/* ---------------------------------------------------------------------
   6.1. STRING FONKSİYONLARI: CONCAT, LEFT, UPPER
   --------------------------------------------------------------------- */
SELECT
    u.UyeID,
    CONCAT(UPPER(u.Ad), N' ', UPPER(u.Soyad)) AS BuyukAdSoyad,
    CONCAT(LEFT(u.Ad, 1), N'. ', u.Soyad) AS KisaAdFormat,
    UPPER(u.Hedef) AS HedefBuyukHarf,
    LEFT(u.Eposta, 12) + N'...' AS EpostaOnizleme,
    LEN(CONCAT(u.Ad, N' ', u.Soyad)) AS AdSoyadUzunlugu
FROM dbo.Uyeler u
ORDER BY u.UyeID;
GO

-- Ürün kartı etiketi oluşturma (CONCAT + UPPER + LEFT)
SELECT
    u.UrunID,
    CONCAT(UPPER(LEFT(k.KategoriAdi, 3)), N'-', RIGHT(CONCAT(N'000', u.UrunID), 3)) AS UrunKodu,
    CONCAT(u.UrunAdi, N' (', u.Gramaj, N' - ', u.Aroma, N')') AS UrunEtiketi,
    u.Fiyat
FROM dbo.Urunler u
INNER JOIN dbo.Kategoriler k ON u.KategoriID = k.KategoriID
ORDER BY UrunKodu;
GO

/* ---------------------------------------------------------------------
   6.2. TARİH FONKSİYONLARI: GETDATE(), DATEDIFF
   --------------------------------------------------------------------- */
-- Üyelerin yaşları, üyelik süreleri ve kalan gün sayıları
SELECT
    uk.KayitID,
    CONCAT(u.Ad, N' ', u.Soyad) AS UyeAdSoyad,
    up.PaketAdi,
    DATEDIFF(YEAR, u.DogumTarihi, GETDATE()) AS Yas,
    uk.BaslangicTarihi,
    uk.BitisTarihi,
    DATEDIFF(DAY, uk.BaslangicTarihi, uk.BitisTarihi) AS ToplamPaketGunu,
    DATEDIFF(DAY, CAST(GETDATE() AS DATE), uk.BitisTarihi) AS KalanGun,
    CASE
        WHEN DATEDIFF(DAY, CAST(GETDATE() AS DATE), uk.BitisTarihi) < 0 THEN N'Süresi Geçti'
        WHEN DATEDIFF(DAY, CAST(GETDATE() AS DATE), uk.BitisTarihi) <= 15 THEN N'Yenileme Yaklaşıyor'
        ELSE N'Aktif Süresi Var'
    END AS TarihDurumu
FROM dbo.UyelikKayitlari uk
INNER JOIN dbo.Uyeler u ON uk.UyeID = u.UyeID
INNER JOIN dbo.UyelikPaketleri up ON uk.PaketID = up.PaketID
ORDER BY KalanGun ASC;
GO

-- Antrenörlerin kıdem hesaplaması (DATEDIFF + GETDATE)
SELECT
    AntrenorID,
    CONCAT(Ad, N' ', Soyad) AS Antrenor,
    IseGirisTarihi,
    DATEDIFF(MONTH, IseGirisTarihi, GETDATE()) AS CalismaSuresiAy,
    CAST(DATEDIFF(DAY, IseGirisTarihi, GETDATE()) / 365.25 AS DECIMAL(4,1)) AS AtlasGymKidemYil,
    DeneyimYili AS ToplamSektorDeneyimi
FROM dbo.Antrenorler
ORDER BY IseGirisTarihi ASC;
GO

/* ---------------------------------------------------------------------
   6.3. MATEMATİK VE TOPLAMA FONKSİYONLARI: AVG, SUM, COUNT (+ MIN, MAX, ROUND)
   --------------------------------------------------------------------- */
-- Atlas Gym Genel Yönetim Özeti (Tek Satır KPI Tablosu)
SELECT
    (SELECT COUNT(*) FROM dbo.Uyeler WHERE AktifMi = 1) AS AktifUyeSayisi,
    (SELECT COUNT(*) FROM dbo.Urunler WHERE AktifMi = 1) AS AktifUrunCesidi,
    (SELECT SUM(StokMiktari) FROM dbo.Urunler) AS ToplamUrunStoku,
    (SELECT ROUND(AVG(Fiyat), 2) FROM dbo.Urunler) AS OrtalamaUrunFiyati,
    (SELECT MIN(Fiyat) FROM dbo.Urunler) AS EnUcuzUrunFiyati,
    (SELECT MAX(Fiyat) FROM dbo.Urunler) AS EnPahaliUrunFiyati,
    (SELECT SUM(OdenenTutar) FROM dbo.UyelikKayitlari) AS ToplamUyelikGeliri,
    (SELECT SUM(ToplamTutar) FROM dbo.Siparisler WHERE SiparisDurumu <> N'İptal') AS ToplamMagazaCirosu,
    (SELECT ROUND(AVG(ToplamTutar), 2) FROM dbo.Siparisler WHERE SiparisDurumu <> N'İptal') AS OrtalamaSiparisTutari,
    (SELECT COUNT(*) FROM dbo.Siparisler) AS ToplamSiparisSayisi;
GO
