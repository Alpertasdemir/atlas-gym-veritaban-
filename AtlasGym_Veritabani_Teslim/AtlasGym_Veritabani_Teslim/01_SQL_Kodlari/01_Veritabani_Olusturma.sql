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
