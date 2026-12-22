/* =====================================================================
   ATLAS GYM - 03_Sorgular.sql
   Açıklama: MBLP103 Final Ödevi Bölüm 5 kapsamında;
             - Basit ve Koşullu Sorgular
             - Çoklu Tablo Sorguları (INNER JOIN, LEFT JOIN)
             - Gruplama ve Toplama Fonksiyonları (GROUP BY, HAVING, COUNT, SUM, AVG)
             - Alt Sorgular (Subqueries: IN, Skaler, EXISTS)
             - Veri Güncelleme ve Silme (UPDATE ve DELETE)
   ===================================================================== */

USE AtlasGymDB;
GO

/* =====================================================================
   5.1. BASİT VE KOŞULLU SORGULAR
   ===================================================================== */

-- Sorgu 1: Tüm üyelik paketlerini fiyata göre artan sırada listele
SELECT PaketID, PaketAdi, SureAy, SureGun, Fiyat, SupplementIndirimOrani, PTSeansHakki
FROM dbo.UyelikPaketleri
ORDER BY Fiyat ASC;
GO

-- Sorgu 2: Fiyatı 500 TL ile 1500 TL arasında olan öne çıkan veya stoklu ürünler
SELECT UrunID, UrunAdi, Gramaj, Aroma, Fiyat, StokMiktari, OneCikanMi
FROM dbo.Urunler
WHERE Fiyat BETWEEN 500 AND 1500
  AND StokMiktari >= 20
ORDER BY Fiyat DESC;
GO

-- Sorgu 3: Hedefi 'Kas kazanmak' olan ve 2000 yılı veya sonrası doğumlu üyeler
SELECT UyeID, Ad, Soyad, Eposta, DogumTarihi, Hedef
FROM dbo.Uyeler
WHERE Hedef = N'Kas kazanmak'
  AND DogumTarihi >= '2000-01-01'
ORDER BY DogumTarihi ASC;
GO

-- Sorgu 4: Okunmamış iletişim mesajlarını tarihe göre en yeniden eskiye listele
SELECT MesajID, AdSoyad, Eposta, Konu, Mesaj, GonderimTarihi
FROM dbo.IletisimMesajlari
WHERE OkunduMu = 0
ORDER BY GonderimTarihi DESC;
GO

/* =====================================================================
   5.2. BİRDEN FAZLA TABLOYA DAYALI SORGULAR (JOIN)
   ===================================================================== */

-- Sorgu 5: Aktif üyelerin paket ve atanmış antrenör bilgileri (4 tablolu JOIN)
SELECT
    uk.KayitID,
    u.Ad + N' ' + u.Soyad AS UyeAdSoyad,
    up.PaketAdi,
    ISNULL(a.Ad + N' ' + a.Soyad, N'Atanmadı') AS AntrenorAdSoyad,
    uk.BaslangicTarihi,
    uk.BitisTarihi,
    uk.OdenenTutar,
    uk.OdemeYontemi,
    uk.Durum
FROM dbo.UyelikKayitlari uk
INNER JOIN dbo.Uyeler u ON uk.UyeID = u.UyeID
INNER JOIN dbo.UyelikPaketleri up ON uk.PaketID = up.PaketID
LEFT JOIN dbo.Antrenorler a ON uk.AntrenorID = a.AntrenorID
WHERE uk.Durum = N'Aktif'
ORDER BY uk.BitisTarihi ASC;
GO

-- Sorgu 6: Tüm ürünlerin kategori adlarıyla birlikte listelenmesi
SELECT
    u.UrunID,
    k.KategoriAdi,
    u.UrunAdi,
    u.Gramaj,
    u.Aroma,
    u.Fiyat,
    u.StokMiktari
FROM dbo.Urunler u
INNER JOIN dbo.Kategoriler k ON u.KategoriID = k.KategoriID
ORDER BY k.KategoriAdi, u.Fiyat DESC;
GO

-- Sorgu 7: Sipariş detaylarının üye ve ürün bazlı dökümü (4 tablolu JOIN)
SELECT
    s.SiparisID,
    u.Ad + N' ' + u.Soyad AS UyeAdSoyad,
    CAST(s.SiparisTarihi AS DATE) AS SiparisTarihi,
    ur.UrunAdi,
    sd.Adet,
    sd.BirimFiyat,
    sd.SatirToplami,
    s.IndirimOrani,
    s.SiparisDurumu
FROM dbo.SiparisDetay sd
INNER JOIN dbo.Siparisler s ON sd.SiparisID = s.SiparisID
INNER JOIN dbo.Uyeler u ON s.UyeID = u.UyeID
INNER JOIN dbo.Urunler ur ON sd.UrunID = ur.UrunID
ORDER BY s.SiparisID, sd.DetayID;
GO

-- Sorgu 8: Tüm antrenörlerin hazırladığı hareket sayısı (LEFT JOIN - sıfır olanlar dahil)
SELECT
    a.AntrenorID,
    a.Ad + N' ' + a.Soyad AS Antrenor,
    a.UzmanlikAlani,
    COUNT(h.HareketID) AS HazirladigiHareketSayisi
FROM dbo.Antrenorler a
LEFT JOIN dbo.Hareketler h ON a.AntrenorID = h.AntrenorID
GROUP BY a.AntrenorID, a.Ad, a.Soyad, a.UzmanlikAlani
ORDER BY HazirladigiHareketSayisi DESC, Antrenor ASC;
GO

/* =====================================================================
   5.3. GRUPLAMA VE TOPLAMA FONKSİYONLARI (GROUP BY, HAVING)
   ===================================================================== */

-- Sorgu 9: Kategori bazında ürün sayısı, ortalama fiyat ve toplam stok değeri
SELECT
    k.KategoriAdi,
    COUNT(u.UrunID) AS UrunSayisi,
    CAST(AVG(u.Fiyat) AS DECIMAL(10,2)) AS OrtalamaFiyat,
    SUM(u.StokMiktari) AS ToplamStokAdedi,
    CAST(SUM(u.Fiyat * u.StokMiktari) AS DECIMAL(12,2)) AS ToplamStokDegeri
FROM dbo.Kategoriler k
INNER JOIN dbo.Urunler u ON k.KategoriID = u.KategoriID
GROUP BY k.KategoriAdi
ORDER BY ToplamStokDegeri DESC;
GO

-- Sorgu 10: Ödeme yöntemine göre üyelik gelirleri ve kayıt sayıları
SELECT
    OdemeYontemi,
    COUNT(*) AS KayitSayisi,
    SUM(OdenenTutar) AS ToplamGelir,
    CAST(AVG(OdenenTutar) AS DECIMAL(10,2)) AS OrtalamaTutar
FROM dbo.UyelikKayitlari
GROUP BY OdemeYontemi
ORDER BY ToplamGelir DESC;
GO

-- Sorgu 11: Toplam harcaması 1.500 TL'yi geçen en değerli mağaza müşterileri (HAVING)
SELECT
    u.UyeID,
    u.Ad + N' ' + u.Soyad AS UyeAdSoyad,
    COUNT(s.SiparisID) AS SiparisSayisi,
    SUM(s.AraToplam) AS IndirimsizToplam,
    SUM(s.ToplamTutar) AS IndirimliToplam
FROM dbo.Uyeler u
INNER JOIN dbo.Siparisler s ON u.UyeID = s.UyeID
GROUP BY u.UyeID, u.Ad, u.Soyad
HAVING SUM(s.ToplamTutar) > 1500
ORDER BY IndirimliToplam DESC;
GO

/* =====================================================================
   5.4. ALT SORGULAR (SUBQUERIES)
   ===================================================================== */

-- Sorgu 12: Fiyatı tüm ürünlerin ortalama fiyatının üzerinde olan ürünler (Skaler alt sorgu)
SELECT UrunID, UrunAdi, Aroma, Fiyat
FROM dbo.Urunler
WHERE Fiyat > (SELECT AVG(Fiyat) FROM dbo.Urunler)
ORDER BY Fiyat DESC;
GO

-- Sorgu 13: Henüz hiç supplement siparişi vermemiş üyeler (NOT IN / NOT EXISTS)
SELECT UyeID, Ad, Soyad, Eposta, Hedef
FROM dbo.Uyeler u
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.Siparisler s WHERE s.UyeID = u.UyeID
);
GO

-- Sorgu 14: Whey Protein veya Kreatin Monohidrat satın almış üyeler (IN alt sorgusu)
SELECT DISTINCT u.UyeID, u.Ad + N' ' + u.Soyad AS UyeAdSoyad, u.Eposta
FROM dbo.Uyeler u
WHERE u.UyeID IN (
    SELECT s.UyeID
    FROM dbo.Siparisler s
    INNER JOIN dbo.SiparisDetay sd ON s.SiparisID = sd.SiparisID
    INNER JOIN dbo.Urunler ur ON sd.UrunID = ur.UrunID
    WHERE ur.UrunAdi IN (N'Whey Protein', N'Kreatin Monohidrat')
)
ORDER BY UyeAdSoyad;
GO

/* =====================================================================
   5.5. VERİ GÜNCELLEME VE SİLME (UPDATE ve DELETE)
   Örneklerin veritabanındaki ana kayıtları bozmaması için transaction
   içinde çalıştırılıp gösterim sonrası geri alınabilir (veya test kaydı silinir).
   ===================================================================== */

-- Örnek 15 (UPDATE): 'OkunduMu = 0' olan iletişim mesajlarından ID=9'u okundu olarak işaretle
BEGIN TRANSACTION;
    UPDATE dbo.IletisimMesajlari
    SET OkunduMu = 1
    WHERE MesajID = 9;

    SELECT MesajID, AdSoyad, Konu, OkunduMu
    FROM dbo.IletisimMesajlari
    WHERE MesajID = 9;
ROLLBACK TRANSACTION;
GO

-- Örnek 16 (UPDATE): Stok miktarı 25'in altında olan tüm ürünlere %5 zam yapmadan önce/sonra önizleme
BEGIN TRANSACTION;
    UPDATE dbo.Urunler
    SET Fiyat = ROUND(Fiyat * 1.05, 2)
    WHERE StokMiktari < 25;

    SELECT UrunID, UrunAdi, StokMiktari, Fiyat AS GuncelTestFiyati
    FROM dbo.Urunler
    WHERE StokMiktari < 25;
ROLLBACK TRANSACTION;
GO

-- Örnek 17 (DELETE): Geçici bir test mesajı ekleyip DELETE ile silme işlemi
INSERT INTO dbo.IletisimMesajlari (UyeID, AdSoyad, Eposta, Konu, Mesaj)
VALUES (NULL, N'Test Kullanıcı', N'test@ornek.com', N'Genel bilgi', N'Silme testi amaçlı geçici mesaj.');

SELECT MesajID, AdSoyad, Konu FROM dbo.IletisimMesajlari WHERE Eposta = N'test@ornek.com';

DELETE FROM dbo.IletisimMesajlari
WHERE Eposta = N'test@ornek.com';

SELECT COUNT(*) AS KalanTestKayitSayisi FROM dbo.IletisimMesajlari WHERE Eposta = N'test@ornek.com';
GO
