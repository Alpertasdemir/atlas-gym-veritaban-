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
