
-- #####################################################################
-- BÖLÜM: 01_Veritabani_Olusturma.sql
-- #####################################################################

/* =====================================================================
   T.C. İSTANBUL AREL ÜNİVERSİTESİ
   MESLEK YÜKSEKOKULU - BİLGİSAYAR PROGRAMCILIĞI PROGRAMI
   Ders        : MBLP103 Veritabanı Tasarımı ve Yapısal Sorgulama
   Dönem       : 2026-2027 Güz - Final Ödevi
   Öğretim Gör.: Öğr. Gör. Aynur KÖRÜKÇÜOĞLU
   Öğrenci     : Alper Ali TAŞDEMİR - 2610300020
   Proje       : ATLAS GYM - Spor Salonu, Üyelik ve Supplement Mağazası
   Dosya       : 01_Veritabani_Olusturma.sql
   Açıklama    : Veritabanı, tablolar, birincil/yabancı anahtarlar (PK/FK)
                 ve veri bütünlüğü kısıtlamalarını (UNIQUE, CHECK, DEFAULT)
                 oluşturur. (Microsoft SQL Server 2019/2022 uyumludur.)
   ===================================================================== */

-- Eğer aynı isimde veritabanı varsa temiz kurulum için kaldır
USE master;
GO

IF DB_ID(N'AtlasGymDB') IS NOT NULL
BEGIN
    ALTER DATABASE AtlasGymDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE AtlasGymDB;
END
GO

-- Türkçe sıralama ve karakter desteğiyle veritabanını oluştur
CREATE DATABASE AtlasGymDB
COLLATE Turkish_CI_AS;
GO

USE AtlasGymDB;
GO

/* ---------------------------------------------------------------------
   1. KATEGORILER
   Supplement mağazasındaki ürün kategorilerini tutar.
   --------------------------------------------------------------------- */
CREATE TABLE dbo.Kategoriler (
    KategoriID   INT IDENTITY(1,1) NOT NULL,
    KategoriAdi  NVARCHAR(50)      NOT NULL,
    Aciklama     NVARCHAR(200)     NULL,
    AktifMi      BIT               NOT NULL CONSTRAINT DF_Kategoriler_AktifMi DEFAULT (1),

    CONSTRAINT PK_Kategoriler PRIMARY KEY CLUSTERED (KategoriID),
    CONSTRAINT UQ_Kategoriler_KategoriAdi UNIQUE (KategoriAdi)
);
GO

/* ---------------------------------------------------------------------
   2. URUNLER
   Atlas Gym supplement mağazasındaki protein ve takviye ürünleri.
   İlişki: Kategoriler (1) -> Urunler (N)
   --------------------------------------------------------------------- */
CREATE TABLE dbo.Urunler (
    UrunID        INT IDENTITY(1,1) NOT NULL,
    KategoriID    INT               NOT NULL,
    UrunAdi       NVARCHAR(100)     NOT NULL,
    Aciklama      NVARCHAR(300)     NULL,
    Gramaj        NVARCHAR(30)      NOT NULL,
    Aroma         NVARCHAR(40)      NOT NULL,
    Fiyat         DECIMAL(10,2)     NOT NULL,
    StokMiktari   INT               NOT NULL CONSTRAINT DF_Urunler_Stok DEFAULT (0),
    HedefOnerisi  NVARCHAR(100)     NULL,
    GorselYolu    NVARCHAR(150)     NULL,
    OneCikanMi    BIT               NOT NULL CONSTRAINT DF_Urunler_OneCikan DEFAULT (0),
    AktifMi       BIT               NOT NULL CONSTRAINT DF_Urunler_AktifMi DEFAULT (1),

    CONSTRAINT PK_Urunler PRIMARY KEY CLUSTERED (UrunID),
    CONSTRAINT FK_Urunler_Kategoriler FOREIGN KEY (KategoriID)
        REFERENCES dbo.Kategoriler (KategoriID),
    CONSTRAINT CK_Urunler_Fiyat CHECK (Fiyat > 0),
    CONSTRAINT CK_Urunler_Stok CHECK (StokMiktari >= 0)
);
GO

/* ---------------------------------------------------------------------
   3. UYELIKPAKETLERI
   Salon üyelik paketleri, süreleri, fiyatları ve avantajları.
   --------------------------------------------------------------------- */
CREATE TABLE dbo.UyelikPaketleri (
    PaketID                 INT IDENTITY(1,1) NOT NULL,
    PaketAdi                NVARCHAR(60)      NOT NULL,
    SureAy                  INT               NOT NULL,
    SureGun                 INT               NOT NULL,
    Fiyat                   DECIMAL(10,2)     NOT NULL,
    SupplementIndirimOrani  DECIMAL(5,2)      NOT NULL CONSTRAINT DF_Paket_Indirim DEFAULT (0),
    PTSeansHakki            INT               NOT NULL CONSTRAINT DF_Paket_PT DEFAULT (0),
    GrupDersiSinirsiz       BIT               NOT NULL CONSTRAINT DF_Paket_Grup DEFAULT (0),
    MisafirHakkiAylik       INT               NOT NULL CONSTRAINT DF_Paket_Misafir DEFAULT (0),
    Ozellikler              NVARCHAR(300)     NULL,
    PopulerMi               BIT               NOT NULL CONSTRAINT DF_Paket_Populer DEFAULT (0),
    AktifMi                 BIT               NOT NULL CONSTRAINT DF_Paket_AktifMi DEFAULT (1),

    CONSTRAINT PK_UyelikPaketleri PRIMARY KEY CLUSTERED (PaketID),
    CONSTRAINT UQ_UyelikPaketleri_Adi UNIQUE (PaketAdi),
    CONSTRAINT CK_Paket_SureAy CHECK (SureAy >= 0),
    CONSTRAINT CK_Paket_SureGun CHECK (SureGun > 0),
    CONSTRAINT CK_Paket_Fiyat CHECK (Fiyat >= 0),
    CONSTRAINT CK_Paket_Indirim CHECK (SupplementIndirimOrani BETWEEN 0 AND 50),
    CONSTRAINT CK_Paket_PT CHECK (PTSeansHakki >= 0),
    CONSTRAINT CK_Paket_Misafir CHECK (MisafirHakkiAylik >= 0)
);
GO

/* ---------------------------------------------------------------------
   4. ANTRENORLER
   Personal trainer ve grup dersi eğitmenleri.
   --------------------------------------------------------------------- */
CREATE TABLE dbo.Antrenorler (
    AntrenorID      INT IDENTITY(1,1) NOT NULL,
    Ad              NVARCHAR(40)      NOT NULL,
    Soyad           NVARCHAR(40)      NOT NULL,
    UzmanlikAlani   NVARCHAR(80)      NOT NULL,
    Telefon         NVARCHAR(20)      NOT NULL,
    Eposta          NVARCHAR(100)     NOT NULL,
    DeneyimYili     INT               NOT NULL,
    IseGirisTarihi  DATE              NOT NULL,
    Maas            DECIMAL(10,2)     NOT NULL,
    AktifMi         BIT               NOT NULL CONSTRAINT DF_Antrenor_AktifMi DEFAULT (1),

    CONSTRAINT PK_Antrenorler PRIMARY KEY CLUSTERED (AntrenorID),
    CONSTRAINT UQ_Antrenorler_Telefon UNIQUE (Telefon),
    CONSTRAINT UQ_Antrenorler_Eposta UNIQUE (Eposta),
    CONSTRAINT CK_Antrenor_Deneyim CHECK (DeneyimYili >= 0),
    CONSTRAINT CK_Antrenor_Maas CHECK (Maas > 0)
);
GO

/* ---------------------------------------------------------------------
   5. UYELER
   Web sitesindeki online kayıt formundan gelen üye bilgileri.
   --------------------------------------------------------------------- */
CREATE TABLE dbo.Uyeler (
    UyeID        INT IDENTITY(1,1) NOT NULL,
    Ad           NVARCHAR(40)      NOT NULL,
    Soyad        NVARCHAR(40)      NOT NULL,
    Eposta       NVARCHAR(100)     NOT NULL,
    Telefon      NVARCHAR(20)      NOT NULL,
    DogumTarihi  DATE              NOT NULL,
    Cinsiyet     CHAR(1)           NOT NULL,
    Hedef        NVARCHAR(30)      NOT NULL,
    EkNot        NVARCHAR(250)     NULL,
    KvkkOnay     BIT               NOT NULL CONSTRAINT DF_Uyeler_Kvkk DEFAULT (1),
    KayitTarihi  DATE              NOT NULL CONSTRAINT DF_Uyeler_KayitTarihi DEFAULT (CAST(GETDATE() AS DATE)),
    AktifMi      BIT               NOT NULL CONSTRAINT DF_Uyeler_AktifMi DEFAULT (1),

    CONSTRAINT PK_Uyeler PRIMARY KEY CLUSTERED (UyeID),
    CONSTRAINT UQ_Uyeler_Eposta UNIQUE (Eposta),
    CONSTRAINT CK_Uyeler_Cinsiyet CHECK (Cinsiyet IN ('E', 'K')),
    CONSTRAINT CK_Uyeler_Hedef CHECK (Hedef IN (N'Kilo vermek', N'Kas kazanmak', N'Kondisyon'))
);
GO

/* ---------------------------------------------------------------------
   6. UYELIKKAYITLARI
   Üyelerin satın aldığı/yenilediği üyelik kayıtları (üyelik geçmişi).
   İlişkiler:
     Uyeler (1)          -> UyelikKayitlari (N)
     UyelikPaketleri (1) -> UyelikKayitlari (N)
     Antrenorler (1)     -> UyelikKayitlari (0..N)
   --------------------------------------------------------------------- */
CREATE TABLE dbo.UyelikKayitlari (
    KayitID          INT IDENTITY(1,1) NOT NULL,
    UyeID            INT               NOT NULL,
    PaketID          INT               NOT NULL,
    AntrenorID       INT               NULL,
    BaslangicTarihi  DATE              NOT NULL,
    BitisTarihi      DATE              NOT NULL,
    OdenenTutar      DECIMAL(10,2)     NOT NULL,
    OdemeYontemi     NVARCHAR(20)      NOT NULL,
    Durum            NVARCHAR(20)      NOT NULL CONSTRAINT DF_Kayit_Durum DEFAULT (N'Aktif'),
    KayitTarihi      DATETIME          NOT NULL CONSTRAINT DF_Kayit_Tarih DEFAULT (GETDATE()),

    CONSTRAINT PK_UyelikKayitlari PRIMARY KEY CLUSTERED (KayitID),
    CONSTRAINT FK_UyelikKayitlari_Uyeler FOREIGN KEY (UyeID)
        REFERENCES dbo.Uyeler (UyeID),
    CONSTRAINT FK_UyelikKayitlari_Paketler FOREIGN KEY (PaketID)
        REFERENCES dbo.UyelikPaketleri (PaketID),
    CONSTRAINT FK_UyelikKayitlari_Antrenorler FOREIGN KEY (AntrenorID)
        REFERENCES dbo.Antrenorler (AntrenorID),
    CONSTRAINT CK_Kayit_Tarih CHECK (BitisTarihi >= BaslangicTarihi),
    CONSTRAINT CK_Kayit_Tutar CHECK (OdenenTutar >= 0),
    CONSTRAINT CK_Kayit_Odeme CHECK (OdemeYontemi IN (N'Nakit', N'Kart', N'Havale', N'Ücretsiz Deneme')),
    CONSTRAINT CK_Kayit_Durum CHECK (Durum IN (N'Aktif', N'Süresi Doldu', N'Donduruldu', N'İptal'))
);
GO

/* ---------------------------------------------------------------------
   7. SIPARISLER
   Üyelerin salon içi supplement mağazasından yaptığı sipariş başlıkları.
   İlişki: Uyeler (1) -> Siparisler (N)
   --------------------------------------------------------------------- */
CREATE TABLE dbo.Siparisler (
    SiparisID      INT IDENTITY(1,1) NOT NULL,
    UyeID          INT               NOT NULL,
    SiparisTarihi  DATETIME          NOT NULL CONSTRAINT DF_Siparis_Tarih DEFAULT (GETDATE()),
    AraToplam      DECIMAL(10,2)     NOT NULL CONSTRAINT DF_Siparis_AraToplam DEFAULT (0),
    IndirimOrani   DECIMAL(5,2)      NOT NULL CONSTRAINT DF_Siparis_Indirim DEFAULT (0),
    ToplamTutar    DECIMAL(10,2)     NOT NULL CONSTRAINT DF_Siparis_Toplam DEFAULT (0),
    OdemeYontemi   NVARCHAR(20)      NOT NULL,
    SiparisDurumu  NVARCHAR(20)      NOT NULL CONSTRAINT DF_Siparis_Durum DEFAULT (N'Teslim Edildi'),

    CONSTRAINT PK_Siparisler PRIMARY KEY CLUSTERED (SiparisID),
    CONSTRAINT FK_Siparisler_Uyeler FOREIGN KEY (UyeID)
        REFERENCES dbo.Uyeler (UyeID),
    CONSTRAINT CK_Siparis_AraToplam CHECK (AraToplam >= 0),
    CONSTRAINT CK_Siparis_Indirim CHECK (IndirimOrani BETWEEN 0 AND 50),
    CONSTRAINT CK_Siparis_Toplam CHECK (ToplamTutar >= 0),
    CONSTRAINT CK_Siparis_Odeme CHECK (OdemeYontemi IN (N'Nakit', N'Kart')),
    CONSTRAINT CK_Siparis_Durum CHECK (SiparisDurumu IN (N'Hazırlanıyor', N'Teslim Edildi', N'İptal'))
);
GO

/* ---------------------------------------------------------------------
   8. SIPARISDETAY
   Her siparişin ürün kalemlerini (çoktan-çoğa ilişki çözüm tablosu) tutar.
   İlişkiler:
     Siparisler (1) -> SiparisDetay (N)
     Urunler (1)    -> SiparisDetay (N)
   --------------------------------------------------------------------- */
CREATE TABLE dbo.SiparisDetay (
    DetayID       INT IDENTITY(1,1) NOT NULL,
    SiparisID     INT               NOT NULL,
    UrunID        INT               NOT NULL,
    Adet          INT               NOT NULL,
    BirimFiyat    DECIMAL(10,2)     NOT NULL,
    SatirToplami  DECIMAL(10,2)     NOT NULL,

    CONSTRAINT PK_SiparisDetay PRIMARY KEY CLUSTERED (DetayID),
    CONSTRAINT FK_SiparisDetay_Siparisler FOREIGN KEY (SiparisID)
        REFERENCES dbo.Siparisler (SiparisID),
    CONSTRAINT FK_SiparisDetay_Urunler FOREIGN KEY (UrunID)
        REFERENCES dbo.Urunler (UrunID),
    CONSTRAINT CK_SiparisDetay_Adet CHECK (Adet > 0),
    CONSTRAINT CK_SiparisDetay_Fiyat CHECK (BirimFiyat > 0),
    CONSTRAINT CK_SiparisDetay_Toplam CHECK (SatirToplami > 0)
);
GO

/* ---------------------------------------------------------------------
   9. HAREKETLER
   Web sitesindeki hareket rehberinde yer alan egzersizler ve anlatımları.
   İlişki: Antrenorler (1) -> Hareketler (0..N)
   --------------------------------------------------------------------- */
CREATE TABLE dbo.Hareketler (
    HareketID       INT IDENTITY(1,1) NOT NULL,
    AntrenorID      INT               NULL,
    HareketAdi      NVARCHAR(80)      NOT NULL,
    HedefKasGrubu   NVARCHAR(80)      NOT NULL,
    SetSayisi       INT               NOT NULL,
    TekrarAraligi   NVARCHAR(30)      NOT NULL,
    ZorlukSeviyesi  NVARCHAR(20)      NOT NULL,
    Adimlar         NVARCHAR(600)     NOT NULL,
    Ipucu           NVARCHAR(200)     NULL,
    GorselYolu      NVARCHAR(150)     NULL,

    CONSTRAINT PK_Hareketler PRIMARY KEY CLUSTERED (HareketID),
    CONSTRAINT UQ_Hareketler_Adi UNIQUE (HareketAdi),
    CONSTRAINT FK_Hareketler_Antrenorler FOREIGN KEY (AntrenorID)
        REFERENCES dbo.Antrenorler (AntrenorID),
    CONSTRAINT CK_Hareket_Set CHECK (SetSayisi > 0),
    CONSTRAINT CK_Hareket_Zorluk CHECK (ZorlukSeviyesi IN (N'Başlangıç', N'Orta', N'İleri'))
);
GO

/* ---------------------------------------------------------------------
   10. ILETISIMMESAJLARI
   Web sitesindeki iletişim sayfası üzerinden gönderilen mesajlar.
   İlişki: Uyeler (1) -> IletisimMesajlari (0..N) (misafirler için NULL)
   --------------------------------------------------------------------- */
CREATE TABLE dbo.IletisimMesajlari (
    MesajID         INT IDENTITY(1,1) NOT NULL,
    UyeID           INT               NULL,
    AdSoyad         NVARCHAR(80)      NOT NULL,
    Eposta          NVARCHAR(100)     NOT NULL,
    Konu            NVARCHAR(40)      NOT NULL,
    Mesaj           NVARCHAR(500)     NOT NULL,
    GonderimTarihi  DATETIME          NOT NULL CONSTRAINT DF_Mesaj_Tarih DEFAULT (GETDATE()),
    OkunduMu        BIT               NOT NULL CONSTRAINT DF_Mesaj_Okundu DEFAULT (0),

    CONSTRAINT PK_IletisimMesajlari PRIMARY KEY CLUSTERED (MesajID),
    CONSTRAINT FK_IletisimMesajlari_Uyeler FOREIGN KEY (UyeID)
        REFERENCES dbo.Uyeler (UyeID),
    CONSTRAINT CK_Mesaj_Konu CHECK (Konu IN (
        N'Genel bilgi',
        N'Üyelik',
        N'Ürün / sipariş',
        N'Personal trainer',
        N'Şikayet / öneri'
    ))
);
GO

/* ---------------------------------------------------------------------
   11. ISLEMLOGLARI
   Trigger'lar tarafından otomatik doldurulan denetim (audit) tablosu.
   Silinen kayıtların logunun kalıcı olması için bilinçli olarak FK içermez.
   --------------------------------------------------------------------- */
CREATE TABLE dbo.IslemLoglari (
    LogID             INT IDENTITY(1,1) NOT NULL,
    TabloAdi          NVARCHAR(50)      NOT NULL,
    IslemTipi         NVARCHAR(20)      NOT NULL,
    KayitID           INT               NULL,
    Aciklama          NVARCHAR(300)     NOT NULL,
    IslemKullanicisi  NVARCHAR(100)     NOT NULL CONSTRAINT DF_Log_Kullanici DEFAULT (SYSTEM_USER),
    IslemTarihi       DATETIME          NOT NULL CONSTRAINT DF_Log_Tarih DEFAULT (GETDATE()),

    CONSTRAINT PK_IslemLoglari PRIMARY KEY CLUSTERED (LogID),
    CONSTRAINT CK_Log_Tip CHECK (IslemTipi IN (N'INSERT', N'UPDATE', N'DELETE'))
);
GO

PRINT N'AtlasGymDB veritabanı ve 11 tablo başarıyla oluşturuldu.';
GO


-- #####################################################################
-- BÖLÜM: 02_Veri_Girisi.sql
-- #####################################################################

/* =====================================================================
   ATLAS GYM - 02_Veri_Girisi.sql
   Açıklama: Tüm 11 tabloya (her tabloda en az 10-22 kayıt) Atlas Gym
             web sitesiyle birebir uyumlu örnek veriler ekler.
   ===================================================================== */

USE AtlasGymDB;
GO

/* ---------------------------------------------------------------------
   1. KATEGORILER (10 kayıt)
   İlk 6 kategori urunler.html sayfasındaki etiketlerle birebir aynıdır.
   --------------------------------------------------------------------- */
INSERT INTO dbo.Kategoriler (KategoriAdi, Aciklama, AktifMi) VALUES
(N'Protein',                  N'Kas gelişimi ve toparlanma için hızlı/yavaş emilen protein tozları', 1),
(N'Performans',               N'Güç, patlayıcı kuvvet ve antrenman verimliliği destekleri', 1),
(N'Amino Asit',               N'Antrenman sırası ve sonrası kas koruma amino asit karışımları', 1),
(N'Kilo Alma',                N'Yüksek kalorili karbonhidrat ve protein dengeli gainer ürünleri', 1),
(N'Enerji',                   N'Antrenman öncesi odak, enerji ve dayanıklılık formülleri', 1),
(N'Bitkisel',                 N'Hayvansal ürün içermeyen vegan protein ve bitkisel takviyeler', 1),
(N'Vitamin ve Mineral',       N'Günlük bağışıklık, eklem ve genel sağlık destekleri', 1),
(N'Yağ Yakıcı',               N'Definasyon ve yağ yakımı dönemine yönelik sıvı/kapsül destekler', 1),
(N'Toparlanma',               N'Uyku kalitesi ve kas onarımını destekleyen gece formülleri', 1),
(N'Protein Bar ve Atıştırmalık', N'Pratik ve yüksek proteinli ara öğün alternatifleri', 1);
GO

/* ---------------------------------------------------------------------
   2. URUNLER (15 kayıt)
   İlk 6 ürün urunler.html sayfasındaki ürünler, fiyatlar ve aromalardır.
   --------------------------------------------------------------------- */
INSERT INTO dbo.Urunler
(KategoriID, UrunAdi, Aciklama, Gramaj, Aroma, Fiyat, StokMiktari, HedefOnerisi, GorselYolu, OneCikanMi, AktifMi) VALUES
(1, N'Whey Protein',           N'Antrenman sonrası hızlı emilen, 25 g protein içeren klasik seçim.',              N'2 kg',      N'Çikolata',       1290.00, 48, N'Kas kazanmak',         N'images/whey.svg',       1, 1),
(2, N'Kreatin Monohidrat',     N'Güç ve performans odaklı antrenmanlar için en çok tercih edilen takviye.',       N'500 g',     N'Aromasız',        549.00, 62, N'Kas kazanmak',         N'images/kreatin.svg',    1, 1),
(3, N'BCAA 2:1:1',             N'Antrenman sırasında içilebilen, hafif ve ferah amino asit karışımı.',            N'400 g',     N'Limon',           459.00, 40, N'Antrenman performansı',N'images/bcaa.svg',       1, 1),
(4, N'Mass Gainer',            N'Kilo almak isteyenler için karbonhidrat ve protein dengeli karışım.',            N'3 kg',      N'Vanilya',        1490.00, 25, N'Kilo almak',           N'images/gainer.svg',     0, 1),
(5, N'Pre-Workout',            N'Antrenman öncesi enerji ve odak için kafein içeren toz karışım.',                N'300 g',     N'Meyve',           699.00, 35, N'Antrenman performansı',N'images/preworkout.svg', 0, 1),
(6, N'Vegan Protein',          N'Bezelye ve pirinç proteini ile hazırlanan bitkisel protein tozu.',               N'1 kg',      N'Çilek',           890.00, 30, N'Bitkisel beslenme',    N'images/vegan.svg',      0, 1),
(1, N'İzole Whey Protein',     N'Düşük yağ ve şeker oranlı, yüksek saflıkta izole whey protein.',                 N'2 kg',      N'Çilek',          1690.00, 22, N'Kas kazanmak',         NULL,                     0, 1),
(1, N'Casein Protein',         N'Gece boyunca yavaş salınım sağlayan miselar kazein proteini.',                     N'1.8 kg',    N'Vanilya',        1420.00, 18, N'Kas kazanmak',         NULL,                     0, 1),
(3, N'L-Glutamin',             N'Yoğun antrenmanlar sonrası kas onarımı ve bağışıklık desteği.',                  N'300 g',     N'Aromasız',        389.00, 44, N'Toparlanma',           NULL,                     0, 1),
(8, N'L-Karnitin Liquid',      N'Kardiyo öncesi yağ metabolizmasını destekleyen sıvı L-Karnitin.',                N'1000 ml',   N'Portakal',        479.00, 33, N'Kilo vermek',          NULL,                     0, 1),
(7, N'Omega-3 Balık Yağı',     N'EPA ve DHA açısından zengin kalp ve eklem sağlığı desteği.',                     N'90 Kapsül', N'Aromasız',        329.00, 55, N'Genel sağlık',         NULL,                     0, 1),
(7, N'Günlük Multivitamin',    N'Sporculara özel A, B, C, D, E vitaminleri ve mineral kompleksi.',                N'60 Tablet', N'Aromasız',        299.00, 60, N'Genel sağlık',         NULL,                     0, 1),
(9, N'ZMA Gece Desteği',       N'Çinko, magnezyum ve B6 vitamini ile uyku ve toparlanma formülü.',                N'90 Kapsül', N'Aromasız',        359.00, 28, N'Toparlanma',           NULL,                     0, 1),
(10,N'Protein Bar (12''li)',   N'Her bar 20 g protein içeren şeker ilavesiz pratik atıştırmalık kutusu.',          N'600 g',     N'Çikolata Fıstık', 540.00, 20, N'Ara öğün',             NULL,                     0, 1),
(2, N'Elektrolit Hidrasyon',   N'Terle kaybedilen sodyum, potasyum ve magnezyumu dengeleyen toz karışım.',        N'400 g',     N'Yeşil Elma',      349.00, 38, N'Antrenman performansı',NULL,                     0, 1);
GO

/* ---------------------------------------------------------------------
   3. UYELIKPAKETLERI (12 kayıt)
   İlk 3 paket uyelik.html sayfasındaki paketlerle birebir aynıdır.
   --------------------------------------------------------------------- */
INSERT INTO dbo.UyelikPaketleri
(PaketAdi, SureAy, SureGun, Fiyat, SupplementIndirimOrani, PTSeansHakki, GrupDersiSinirsiz, MisafirHakkiAylik, Ozellikler, PopulerMi, AktifMi) VALUES
(N'Aylık',                  1,   30,   899.00,  0.00,  0, 0, 0, N'Tüm salon alanlarına giriş, soyunma odası ve duş, hareket rehberi erişimi, taahhüt yok', 0, 1),
(N'3 Aylık',                3,   90,  2299.00, 10.00,  1, 0, 0, N'Aylık pakettekilerin tamamı, 1 PT seansı, %10 supplement indirimi, vücut ölçüm analizi', 1, 1),
(N'Yıllık',                12,  365,  7490.00, 15.00,  1, 1, 2, N'3 aylık pakettekilerin tamamı, sınırsız grup dersi, %15 supplement indirimi, ayda 2 misafir', 0, 1),
(N'Ücretsiz Deneme (7 Gün)',0,    7,     0.00,  0.00,  0, 0, 0, N'Yeni üyelere özel ilk hafta ücretsiz deneme ve tanışma antrenmanı', 0, 1),
(N'6 Aylık Standart',       6,  180,  4190.00, 12.00,  2, 0, 1, N'Tüm alanlara giriş, 2 PT seansı, %12 supplement indirimi, ayda 1 misafir', 0, 1),
(N'Öğrenci Aylık',          1,   30,   649.00,  5.00,  0, 0, 0, N'Geçerli öğrenci belgesiyle tüm alanlara giriş ve %5 supplement indirimi', 0, 1),
(N'Öğrenci 3 Aylık',        3,   90,  1790.00, 10.00,  1, 0, 0, N'Öğrencilere özel 3 aylık paket, 1 PT seansı ve vücut analizi', 0, 1),
(N'Öğrenci Yıllık',        12,  365,  5990.00, 15.00,  2, 1, 1, N'Öğrencilere özel yıllık paket, sınırsız grup dersi ve %15 indirim', 0, 1),
(N'Gündüz (Off-Peak) Aylık',1,   30,   699.00,  0.00,  0, 0, 0, N'Hafta içi 07:00-16:00 saatleri arasında tüm salon alanlarına giriş', 0, 1),
(N'VIP Aylık',              1,   30,  1990.00, 15.00,  4, 1, 2, N'Haftalık birebir PT seansı, sınırsız grup dersi, özel dolap ve %15 indirim', 0, 1),
(N'VIP Yıllık',            12,  365, 16900.00, 20.00, 24, 1, 4, N'Aylık 2 PT seansı, sınırsız grup dersi, ücretsiz havlu, özel dolap, %20 indirim', 0, 1),
(N'Çift / Arkadaş 3 Aylık', 3,   90,  3990.00, 10.00,  2, 1, 1, N'2 kişi için avantajlı 3 aylık ortak paket, grup dersleri dahil', 0, 1);
GO

/* ---------------------------------------------------------------------
   4. ANTRENORLER (10 kayıt)
   --------------------------------------------------------------------- */
INSERT INTO dbo.Antrenorler
(Ad, Soyad, UzmanlikAlani, Telefon, Eposta, DeneyimYili, IseGirisTarihi, Maas, AktifMi) VALUES
(N'Burak',   N'Yılmaz',     N'Hipertrofi ve Güç Antrenmanı',    N'0532 101 2001', N'burak.yilmaz@atlasgym.example',    8, '2021-03-15', 48500.00, 1),
(N'Selin',   N'Demir',      N'Pilates ve Mobilite',             N'0532 101 2002', N'selin.demir@atlasgym.example',     6, '2022-01-10', 42000.00, 1),
(N'Emre',    N'Kaya',       N'Powerlifting ve Serbest Ağırlık', N'0532 101 2003', N'emre.kaya@atlasgym.example',       9, '2020-09-01', 51000.00, 1),
(N'Ceren',   N'Aydın',      N'HIIT ve Kardiyo Kondisyon',       N'0532 101 2004', N'ceren.aydin@atlasgym.example',     5, '2023-02-20', 39500.00, 1),
(N'Mert',    N'Çelik',      N'Fonksiyonel Antrenman',           N'0532 101 2005', N'mert.celik@atlasgym.example',      7, '2021-11-05', 45000.00, 1),
(N'Ece',     N'Şahin',      N'Vücut Şekillendirme ve Beslenme', N'0532 101 2006', N'ece.sahin@atlasgym.example',       4, '2024-04-01', 37500.00, 1),
(N'Kaan',    N'Öztürk',     N'Vücut Geliştirme (Bodybuilding)', N'0532 101 2007', N'kaan.ozturk@atlasgym.example',    10, '2019-06-15', 54000.00, 1),
(N'Zeynep',  N'Arslan',     N'Yoga ve Esneme',                  N'0532 101 2008', N'zeynep.arslan@atlasgym.example',   5, '2023-08-12', 39000.00, 1),
(N'Onur',    N'Koç',        N'Cross Training ve Dayanıklılık',  N'0532 101 2009', N'onur.koc@atlasgym.example',        6, '2022-05-02', 43500.00, 1),
(N'Derya',   N'Aksoy',      N'Postür Düzeltme ve Rehabilitasyon',N'0532 101 2010',N'derya.aksoy@atlasgym.example',     7, '2021-07-19', 46000.00, 1);
GO

/* ---------------------------------------------------------------------
   5. UYELER (15 kayıt)
   --------------------------------------------------------------------- */
INSERT INTO dbo.Uyeler
(Ad, Soyad, Eposta, Telefon, DogumTarihi, Cinsiyet, Hedef, EkNot, KvkkOnay, KayitTarihi, AktifMi) VALUES
(N'Alper Ali', N'Taşdemir',  N'alper.tasdemir@ornek.com',  N'0533 210 1001', '2005-04-12', 'E', N'Kas kazanmak', N'Akşam 18:00 sonrası antrenman tercih ediliyor', 1, '2026-01-10', 1),
(N'Melisa',    N'Korkmaz',   N'melisa.korkmaz@ornek.com',  N'0533 210 1002', '2001-08-23', 'K', N'Kilo vermek',  N'Haftada 3 gün grup derslerine katılmak istiyor', 1, '2026-02-05', 1),
(N'Kerem',     N'Yıldız',    N'kerem.yildiz@ornek.com',    N'0533 210 1003', '1998-11-30', 'E', N'Kas kazanmak', N'Güç artışı ve deadlift tekniği üzerine çalışıyor', 1, '2026-02-18', 1),
(N'Buse',      N'Acar',      N'buse.acar@ornek.com',       N'0533 210 1004', '2003-01-15', 'K', N'Kondisyon',    N'Maraton hazırlığı için kardiyo programı istiyor', 1, '2026-03-02', 1),
(N'Furkan',    N'Güneş',     N'furkan.gunes@ornek.com',    N'0533 210 1005', '1996-06-08', 'E', N'Kilo vermek',  N'Bel fıtığı geçmişi var, kontrollü program önerildi', 1, '2026-03-20', 1),
(N'Elif',      N'Doğan',     N'elif.dogan@ornek.com',      N'0533 210 1006', '2004-09-17', 'K', N'Kondisyon',    N'Sabah 08:00-10:00 arası uygun', 1, '2026-04-14', 1),
(N'Arda',      N'Kılıç',     N'arda.kilic@ornek.com',      N'0533 210 1007', '2000-12-03', 'E', N'Kas kazanmak', N'Öğrenci indiriminden yararlanıyor', 1, '2026-05-01', 1),
(N'İrem',      N'Özdemir',   N'irem.ozdemir@ornek.com',    N'0533 210 1008', '1999-03-27', 'K', N'Kilo vermek',  N'Diyetisyen eşliğinde ilerliyor', 1, '2026-06-11', 1),
(N'Yiğit',     N'Polat',     N'yigit.polat@ornek.com',     N'0533 210 1009', '1994-07-19', 'E', N'Kas kazanmak', N'VIP paket ile haftalık PT seansı alıyor', 1, '2026-07-08', 1),
(N'Nisa',      N'Yalçın',    N'nisa.yalcin@ornek.com',     N'0533 210 1010', '2002-10-05', 'K', N'Kondisyon',    N'Pilates ve esneme derslerini tercih ediyor', 1, '2026-08-19', 1),
(N'Batuhan',   N'Tunç',      N'batuhan.tunc@ornek.com',    N'0533 210 1011', '1997-02-14', 'E', N'Kas kazanmak', N'Supplement konusunda danışmanlık istedi', 1, '2026-09-12', 1),
(N'Sude',      N'Karaca',    N'sude.karaca@ornek.com',     N'0533 210 1012', '2005-05-29', 'K', N'Kilo vermek',  N'İlk hafta ücretsiz deneme sonrası kayıt oldu', 1, '2026-10-01', 1),
(N'Tarık',     N'Erdoğan',   N'tarik.erdogan@ornek.com',   N'0533 210 1013', '1991-01-22', 'E', N'Kondisyon',    N'Yoğun iş temposu nedeniyle hafta sonu ağırlıklı', 1, '2026-10-20', 1),
(N'Cemre',     N'Avcı',      N'cemre.avci@ornek.com',      N'0533 210 1014', '2000-06-16', 'K', N'Kilo vermek',  N'Süt ürünü tüketmiyor, vegan protein önerildi', 1, '2026-11-05', 1),
(N'Deniz',     N'Bozkurt',   N'deniz.bozkurt@ornek.com',   N'0533 210 1015', '2003-11-09', 'E', N'Kas kazanmak', N'Deneme haftasına yeni başladı', 1, '2026-12-16', 1);
GO

/* ---------------------------------------------------------------------
   6. UYELIKKAYITLARI (15 kayıt)
   Aktif, süresi dolmuş, dondurulmuş ve deneme kayıtları bir arada.
   --------------------------------------------------------------------- */
INSERT INTO dbo.UyelikKayitlari
(UyeID, PaketID, AntrenorID, BaslangicTarihi, BitisTarihi, OdenenTutar, OdemeYontemi, Durum, KayitTarihi) VALUES
(1,  3, 1, '2026-01-10', '2027-01-10',  7490.00, N'Kart',            N'Aktif',        '2026-01-10 14:20:00'),
(2,  2, 2, '2026-10-05', '2027-01-03',  2299.00, N'Kart',            N'Aktif',        '2026-10-05 11:05:00'),
(3,  5, 3, '2026-08-18', '2027-02-14',  4190.00, N'Havale',          N'Aktif',        '2026-08-18 16:40:00'),
(4,  1, 4, '2026-09-02', '2026-10-02',   899.00, N'Nakit',           N'Süresi Doldu', '2026-09-02 10:15:00'),
(5,  2, 10,'2026-11-01', '2027-01-30',  2299.00, N'Kart',            N'Donduruldu',   '2026-11-01 18:30:00'),
(6,  9, 8, '2026-12-01', '2026-12-31',   699.00, N'Nakit',           N'Aktif',        '2026-12-01 09:00:00'),
(7,  8, 1, '2026-05-01', '2027-05-01',  5990.00, N'Kart',            N'Aktif',        '2026-05-01 13:10:00'),
(8,  7, 6, '2026-10-11', '2027-01-09',  1790.00, N'Kart',            N'Aktif',        '2026-10-11 15:45:00'),
(9, 11, 7, '2026-07-08', '2027-07-08', 16900.00, N'Havale',          N'Aktif',        '2026-07-08 17:00:00'),
(10, 2, 2, '2026-08-19', '2026-11-17',  2299.00, N'Kart',            N'Süresi Doldu', '2026-08-19 12:30:00'),
(11, 3, 5, '2026-09-12', '2027-09-12',  7490.00, N'Kart',            N'Aktif',        '2026-09-12 19:20:00'),
(12, 6, 4, '2026-12-01', '2026-12-31',   649.00, N'Nakit',           N'Aktif',        '2026-12-01 16:00:00'),
(13,10, 9, '2026-11-25', '2026-12-25',  1990.00, N'Kart',            N'Aktif',        '2026-11-25 14:50:00'),
(14,12, 6, '2026-11-05', '2027-02-03',  3990.00, N'Havale',          N'Aktif',        '2026-11-05 11:25:00'),
(15, 4, NULL,'2026-12-16','2026-12-23',    0.00, N'Ücretsiz Deneme', N'Aktif',        '2026-12-16 17:15:00');
GO

/* ---------------------------------------------------------------------
   7. SIPARISLER (15 kayıt)
   IndirimOrani üyenin aktif paketindeki SupplementIndirimOrani ile uyumludur.
   ToplamTutar = ROUND(AraToplam * (1 - IndirimOrani / 100.0), 2)
   --------------------------------------------------------------------- */
INSERT INTO dbo.Siparisler
(UyeID, SiparisTarihi, AraToplam, IndirimOrani, ToplamTutar, OdemeYontemi, SiparisDurumu) VALUES
(1,  '2026-10-05 18:45:00', 1839.00, 15.00, 1563.15, N'Kart',  N'Teslim Edildi'),
(2,  '2026-10-12 12:20:00',  479.00, 10.00,  431.10, N'Nakit', N'Teslim Edildi'),
(3,  '2026-10-19 19:10:00', 2239.00, 12.00, 1970.32, N'Kart',  N'Teslim Edildi'),
(4,  '2026-10-25 15:00:00',  349.00,  0.00,  349.00, N'Nakit', N'Teslim Edildi'),
(5,  '2026-11-03 17:30:00',  628.00, 10.00,  565.20, N'Kart',  N'Teslim Edildi'),
(6,  '2026-11-09 10:40:00',  299.00,  0.00,  299.00, N'Nakit', N'Teslim Edildi'),
(7,  '2026-11-14 14:15:00', 1490.00, 15.00, 1266.50, N'Kart',  N'Teslim Edildi'),
(8,  '2026-11-20 16:05:00',  890.00, 10.00,  801.00, N'Kart',  N'Teslim Edildi'),
(9,  '2026-11-28 18:55:00', 2857.00, 20.00, 2285.60, N'Kart',  N'Teslim Edildi'),
(10, '2026-12-02 11:30:00',  459.00,  0.00,  459.00, N'Nakit', N'Teslim Edildi'),
(11, '2026-12-05 20:00:00', 1749.00, 15.00, 1486.65, N'Kart',  N'Teslim Edildi'),
(12, '2026-12-09 13:45:00',  540.00,  5.00,  513.00, N'Nakit', N'Teslim Edildi'),
(13, '2026-12-13 15:20:00', 1420.00, 15.00, 1207.00, N'Kart',  N'Hazırlanıyor'),
(14, '2026-12-17 17:10:00', 1249.00, 10.00, 1124.10, N'Kart',  N'Hazırlanıyor'),
(1,  '2026-12-19 19:00:00', 1248.00, 15.00, 1060.80, N'Kart',  N'Hazırlanıyor');
GO

/* ---------------------------------------------------------------------
   8. SIPARISDETAY (24 kayıt)
   Her siparişin ürün kalemleri (AraToplam ile kuruşu kuruşuna tutarlı).
   --------------------------------------------------------------------- */
INSERT INTO dbo.SiparisDetay (SiparisID, UrunID, Adet, BirimFiyat, SatirToplami) VALUES
(1,  1,  1, 1290.00, 1290.00), -- Sipariş 1: 1290 + 549 = 1839
(1,  2,  1,  549.00,  549.00),
(2, 10,  1,  479.00,  479.00), -- Sipariş 2: 479
(3,  7,  1, 1690.00, 1690.00), -- Sipariş 3: 1690 + 549 = 2239
(3,  2,  1,  549.00,  549.00),
(4, 15,  1,  349.00,  349.00), -- Sipariş 4: 349
(5, 11,  1,  329.00,  329.00), -- Sipariş 5: 329 + 299 = 628
(5, 12,  1,  299.00,  299.00),
(6, 12,  1,  299.00,  299.00), -- Sipariş 6: 299
(7,  4,  1, 1490.00, 1490.00), -- Sipariş 7: 1490
(8,  6,  1,  890.00,  890.00), -- Sipariş 8: 890
(9,  1,  1, 1290.00, 1290.00), -- Sipariş 9: 1290 + 699 + 389 + 479 = 2857
(9,  5,  1,  699.00,  699.00),
(9,  9,  1,  389.00,  389.00),
(9, 10,  1,  479.00,  479.00),
(10, 3,  1,  459.00,  459.00), -- Sipariş 10: 459
(11, 1,  1, 1290.00, 1290.00), -- Sipariş 11: 1290 + 459 = 1749
(11, 3,  1,  459.00,  459.00),
(12,14,  1,  540.00,  540.00), -- Sipariş 12: 540
(13, 8,  1, 1420.00, 1420.00), -- Sipariş 13: 1420
(14, 6,  1,  890.00,  890.00), -- Sipariş 14: 890 + 359 = 1249
(14,13,  1,  359.00,  359.00),
(15, 5,  1,  699.00,  699.00), -- Sipariş 15: 699 + 549 = 1248
(15, 2,  1,  549.00,  549.00);
GO

/* ---------------------------------------------------------------------
   9. HAREKETLER (12 kayıt)
   İlk 6 hareket hareketler.html sayfasındaki içerikle birebir aynıdır.
   --------------------------------------------------------------------- */
INSERT INTO dbo.Hareketler
(AntrenorID, HareketAdi, HedefKasGrubu, SetSayisi, TekrarAraligi, ZorlukSeviyesi, Adimlar, Ipucu, GorselYolu) VALUES
(1, N'Squat',         N'Bacak · Kalça',              4, N'8-10',      N'Orta',      N'1) Ayaklar omuz genişliğinde, bar üst sırtta dursun. 2) Göğsü dik tutup kalçayı geriye ve aşağı indir. 3) Uyluklar yere paralel olunca topuklarla iterek kalk. 4) Tepede kalçayı sık ve nefes ver.', N'Dizlerin ayak uçlarıyla aynı yöne baksın.', N'images/squat.svg'),
(1, N'Bench Press',   N'Göğüs · Triceps',            4, N'8-10',      N'Orta',      N'1) Sırtını bench''e yasla, ayakların yerde olsun. 2) Barı omuzdan biraz geniş tut ve göğse kontrollü indir. 3) Dirsekleri gövdeye 45 derece açıyla tut. 4) Barı yukarı it ve nefes ver.', N'Ağır setlerde mutlaka yardımcı iste.', N'images/bench.svg'),
(3, N'Deadlift',      N'Sırt · Kalça · Arka bacak',  3, N'5-6',       N'İleri',     N'1) Bar ayak ortasının üzerinde, ayaklar kalça genişliğinde. 2) Kalçayı geriye iterek eğil, sırtı düz tutup barı kavra. 3) Yere basarak diz ve kalçayı birlikte aç. 4) Tepede dik dur, kontrollü indir.', N'Sırtın yuvarlanıyorsa ağırlığı azalt.', N'images/deadlift.svg'),
(5, N'Şınav',         N'Göğüs · Omuz · Core',        3, N'12-15',     N'Başlangıç', N'1) Eller omuzdan biraz geniş, vücut düz olsun. 2) Karın kaslarını sık, dirsekleri hafif içeride tut. 3) Göğsün yere yaklaşana kadar in. 4) Yere basarak başlangıç pozisyonuna dön.', N'Zorlanırsan dizlerin yerdeyken başla.', N'images/pushup.svg'),
(3, N'Barfiks',       N'Sırt · Biceps',              3, N'6-10',      N'İleri',     N'1) Barı omuzdan geniş kavra ve kolları açık şekilde asıl. 2) Kürek kemiklerini aşağı çekerek harekete başla. 3) Çenen bar hizasını geçene kadar yüksel. 4) Kontrollü şekilde aşağı in.', N'Sallanmadan, kontrollü hareket et.', N'images/pullup.svg'),
(2, N'Plank',         N'Karın · Core',               3, N'30-60 sn',  N'Başlangıç', N'1) Dirsekler omuz altında, önkollar yerde olsun. 2) Vücut baştan topuğa düz bir çizgi oluştursun. 3) Karın ve kalçayı sık, bel çökmesin. 4) Normal nefes al ve süre bitene kadar bekle.', N'Süreyi her hafta biraz artır.', N'images/plank.svg'),
(7, N'Omuz Press',    N'Omuz · Triceps',             4, N'8-12',      N'Orta',      N'1) Dumbbell veya barı omuz hizasında tut. 2) Karın kaslarını sıkıp sırtı düz tut. 3) Ağırlığı baş üzerine kontrollü it. 4) Yavaşça başlangıç hizasına indir.', N'Belini aşırı geriye bükme.', NULL),
(1, N'Lat Pulldown',  N'Sırt · Biceps',              3, N'10-12',     N'Başlangıç', N'1) Geniş barı omuzdan geniş kavra ve uyluklarını ped altına sabitle. 2) Göğsünü hafif yukarı kaldır. 3) Barı üst göğsüne doğru çek. 4) Kontrollü şekilde yukarı bırak.', N'Ağırlığı omuz değil sırt kaslarınla çek.', NULL),
(3, N'Barbell Row',   N'Sırt · Arka omuz · Biceps',  4, N'8-10',      N'Orta',      N'1) Dizleri hafif kırıp gövdeyi öne eğ. 2) Sırtı tamamen düz tut. 3) Barı alt karın bölgesine doğru çek. 4) Kürek kemiklerini sıkıştır ve kontrollü indir.', N'Momentum kullanmadan sabit tempoda yap.', NULL),
(4, N'Lunge',         N'Bacak · Kalça · Denge',      3, N'10-12',     N'Başlangıç', N'1) Dik dur, bir ayağınla ileri doğru geniş adım at. 2) Her iki diz yaklaşık 90 derece olana kadar alçal. 3) Ön topuktan iterek geri dön. 4) Diğer bacakla tekrarla.', N'Ön dizin içe düşmesine izin verme.', NULL),
(7, N'Leg Press',     N'Ön bacak · Kalça',           4, N'10-12',     N'Başlangıç', N'1) Sırt ve kalçanı koltuğa tam yasla. 2) Ayakları platforma omuz genişliğinde yerleştir. 3) Dizler göğse yaklaşana kadar indir. 4) Dizleri kilitlemeden yukarı it.', N'İtiş sonunda diz eklemlerini tamamen kilitleme.', NULL),
(7, N'Biceps Curl',   N'Biceps · Önkol',             3, N'10-12',     N'Başlangıç', N'1) Dumbbellları avuç içi öne bakacak şekilde tut. 2) Dirsekleri gövde yanında sabit bırak. 3) Ağırlıkları omuz hizasına kaldır. 4) Kontrollü bir şekilde başlangıç konumuna indir.', N'Gövdeni sallamadan izole şekilde uygula.', NULL);
GO

/* ---------------------------------------------------------------------
   10. ILETISIMMESAJLARI (12 kayıt)
   Konu değerleri iletisim.html sayfasındaki select listesiyle aynıdır.
   --------------------------------------------------------------------- */
INSERT INTO dbo.IletisimMesajlari
(UyeID, AdSoyad, Eposta, Konu, Mesaj, GonderimTarihi, OkunduMu) VALUES
(1,    N'Alper Ali Taşdemir', N'alper.tasdemir@ornek.com',  N'Ürün / sipariş',   N'Whey Protein çikolatalı stoklarda mevcut mu? Akşam alacağım.', '2026-11-28 15:10:00', 1),
(NULL, N'Ahmet Yılmaz',       N'ahmet.yilmaz@ornek.com',    N'Genel bilgi',      N'İlk hafta ücretsiz deneme için randevu almam gerekiyor mu?', '2026-12-01 10:25:00', 1),
(2,    N'Melisa Korkmaz',     N'melisa.korkmaz@ornek.com',  N'Üyelik',           N'3 aylık paketimi yıllık pakete yükseltmek istiyorum.', '2026-12-03 14:40:00', 1),
(NULL, N'Zehra Demir',        N'zehra.demir@ornek.com',     N'Personal trainer', N'Başlangıç seviyesi için kadın antrenör eşliğinde PT paketi hakkında bilgi alabilir miyim?', '2026-12-05 11:05:00', 1),
(5,    N'Furkan Güneş',       N'furkan.gunes@ornek.com',    N'Üyelik',           N'İş seyahati nedeniyle üyeliğimi 2 hafta dondurmak istiyorum.', '2026-12-07 16:50:00', 1),
(8,    N'İrem Özdemir',       N'irem.ozdemir@ornek.com',    N'Ürün / sipariş',   N'Öğrenci indirimimiz supplement ürünlerinde de geçerli oluyor mu?', '2026-12-10 13:15:00', 1),
(NULL, N'Murat Can',          N'murat.can@ornek.com',       N'Genel bilgi',      N'Hafta sonu çalışma saatleriniz tam olarak nedir?', '2026-12-12 09:30:00', 1),
(11,   N'Batuhan Tunç',       N'batuhan.tunc@ornek.com',    N'Şikayet / öneri',  N'Akşam saatlerinde squat rack sayısı bir adet daha artırılırsa harika olur.', '2026-12-14 20:10:00', 1),
(14,   N'Cemre Avcı',         N'cemre.avci@ornek.com',      N'Ürün / sipariş',   N'Vegan protein çikolata aroması gelecek mi?', '2026-12-16 12:00:00', 0),
(NULL, N'Eren Aydın',         N'eren.aydin@ornek.com',      N'Üyelik',           N'Çift/arkadaş 3 aylık paketi iki farklı kişi ayrı saatlerde kullanabilir mi?', '2026-12-17 17:45:00', 0),
(9,    N'Yiğit Polat',        N'yigit.polat@ornek.com',     N'Personal trainer', N'Bu haftaki PT seansımı cuma akşamına alabilir miyiz?', '2026-12-18 19:20:00', 0),
(15,   N'Deniz Bozkurt',      N'deniz.bozkurt@ornek.com',   N'Genel bilgi',      N'Deneme haftam çok verimli geçti, pazartesi yıllık pakete geçmek istiyorum.', '2026-12-19 18:05:00', 0);
GO

/* ---------------------------------------------------------------------
   11. ISLEMLOGLARI (10 başlangıç denetim kaydı)
   --------------------------------------------------------------------- */
INSERT INTO dbo.IslemLoglari (TabloAdi, IslemTipi, KayitID, Aciklama, IslemKullanicisi, IslemTarihi) VALUES
(N'UyelikPaketleri', N'INSERT',  1, N'Aylık üyelik paketi sisteme tanımlandı (899,00 TL).',       N'AtlasGymAdmin', '2026-01-02 09:00:00'),
(N'UyelikPaketleri', N'INSERT',  2, N'3 Aylık üyelik paketi sisteme tanımlandı (2.299,00 TL).',   N'AtlasGymAdmin', '2026-01-02 09:05:00'),
(N'UyelikPaketleri', N'INSERT',  3, N'Yıllık üyelik paketi sisteme tanımlandı (7.490,00 TL).',    N'AtlasGymAdmin', '2026-01-02 09:10:00'),
(N'Urunler',         N'INSERT',  1, N'Whey Protein (2 kg - Çikolata) mağaza kataloğuna eklendi.', N'AtlasGymAdmin', '2026-01-03 10:00:00'),
(N'Uyeler',          N'INSERT',  1, N'Yeni üye kaydı oluşturuldu: Alper Ali Taşdemir.',           N'WebSitesiForm', '2026-01-10 14:20:00'),
(N'UyelikKayitlari', N'UPDATE',  5, N'Üye #5 (Furkan Güneş) üyeliği Donduruldu durumuna alındı.', N'Resepsiyon',    '2026-12-07 17:00:00'),
(N'Siparisler',      N'INSERT', 13, N'Üye #13 için yeni supplement siparişi oluşturuldu.',        N'MagazaKasa',    '2026-12-13 15:20:00'),
(N'Siparisler',      N'INSERT', 14, N'Üye #14 için yeni supplement siparişi oluşturuldu.',        N'MagazaKasa',    '2026-12-17 17:10:00'),
(N'Uyeler',          N'INSERT', 15, N'Yeni deneme üyesi kaydı: Deniz Bozkurt.',                   N'WebSitesiForm', '2026-12-16 17:15:00'),
(N'Urunler',         N'UPDATE',  1, N'Whey Protein stok miktarı sayım sonrası güncellendi.',       N'DepoSorumlusu', '2026-12-19 18:30:00');
GO

PRINT N'Tüm tablolara başlangıç verileri başarıyla eklendi.';
GO


-- #####################################################################
-- BÖLÜM: 03_Sorgular.sql
-- #####################################################################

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


-- #####################################################################
-- BÖLÜM: 04_Dahili_Fonksiyonlar.sql
-- #####################################################################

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


-- #####################################################################
-- BÖLÜM: 05_StoredProcedure_Trigger_Index.sql
-- #####################################################################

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
