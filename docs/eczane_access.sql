-- ============================================================================
-- Dosya   : eczane_access.sql
-- Aciklama: Eczane VTYS - MS Access (Soru 4) tablo olusturma ve veri girisi
--           Makro (EczaneKurulum.bas) bu dosyayi okuyup komutlari sirayla calistirir.
--           Komutlar ';' ile ayrilir; '--' ile baslayan satirlar yorumdur.
-- Not     : PostgreSQL surumundeki tedarik_denetim tablosu, Access SQL'de
--           tetikleyici (trigger) olmadigi icin Access surumune alinmamistir.
-- ============================================================================

-- ---------------------------------------------------------------- 1) CREATE TABLE
CREATE TABLE hasta (
    hasta_kimlik_no TEXT(11)    NOT NULL,
    ad              TEXT(100)   NOT NULL,
    adres           TEXT(250),
    yas             SMALLINT    NOT NULL,
    CONSTRAINT pk_hasta PRIMARY KEY (hasta_kimlik_no)
);

CREATE TABLE doktor (
    doktor_no       AUTOINCREMENT NOT NULL,
    ad              TEXT(100)   NOT NULL,
    uzmanlik_alani  TEXT(100)   NOT NULL,
    deneyim_yili    SMALLINT    NOT NULL,
    CONSTRAINT pk_doktor PRIMARY KEY (doktor_no)
);

CREATE TABLE ilac (
    ilac_no         AUTOINCREMENT NOT NULL,
    ticari_ad       TEXT(100)   NOT NULL,
    formul          TEXT(250),
    CONSTRAINT pk_ilac PRIMARY KEY (ilac_no),
    CONSTRAINT uq_ilac_ticari_ad UNIQUE (ticari_ad)
);

CREATE TABLE eczane (
    eczane_no       AUTOINCREMENT NOT NULL,
    ad              TEXT(100)   NOT NULL,
    adres           TEXT(250),
    CONSTRAINT pk_eczane PRIMARY KEY (eczane_no)
);

CREATE TABLE eczane_telefon (
    eczane_no       INTEGER     NOT NULL,
    telefon_no      TEXT(15)    NOT NULL,
    CONSTRAINT pk_eczane_telefon PRIMARY KEY (eczane_no, telefon_no),
    CONSTRAINT fk_eczane_telefon_eczane FOREIGN KEY (eczane_no)
        REFERENCES eczane (eczane_no) ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE tedarikci (
    tedarikci_no    AUTOINCREMENT NOT NULL,
    ad              TEXT(100)   NOT NULL,
    adres           TEXT(250),
    CONSTRAINT pk_tedarikci PRIMARY KEY (tedarikci_no)
);

CREATE TABLE muayene (
    muayene_id      AUTOINCREMENT NOT NULL,
    doktor_no       INTEGER     NOT NULL,
    hasta_kimlik_no TEXT(11)    NOT NULL,
    muayene_tarihi  DATETIME    NOT NULL,
    CONSTRAINT pk_muayene PRIMARY KEY (muayene_id),
    CONSTRAINT fk_muayene_doktor FOREIGN KEY (doktor_no)
        REFERENCES doktor (doktor_no) ON UPDATE CASCADE,
    CONSTRAINT fk_muayene_hasta FOREIGN KEY (hasta_kimlik_no)
        REFERENCES hasta (hasta_kimlik_no) ON UPDATE CASCADE,
    CONSTRAINT uq_muayene_doktor_hasta_tarih UNIQUE (doktor_no, hasta_kimlik_no, muayene_tarihi)
);

CREATE TABLE recete (
    recete_id       AUTOINCREMENT NOT NULL,
    doktor_no       INTEGER     NOT NULL,
    hasta_kimlik_no TEXT(11)    NOT NULL,
    ilac_no         INTEGER     NOT NULL,
    recete_tarihi   DATETIME    NOT NULL,
    miktar          INTEGER     NOT NULL,
    CONSTRAINT pk_recete PRIMARY KEY (recete_id),
    CONSTRAINT fk_recete_doktor FOREIGN KEY (doktor_no)
        REFERENCES doktor (doktor_no) ON UPDATE CASCADE,
    CONSTRAINT fk_recete_hasta FOREIGN KEY (hasta_kimlik_no)
        REFERENCES hasta (hasta_kimlik_no) ON UPDATE CASCADE,
    CONSTRAINT fk_recete_ilac FOREIGN KEY (ilac_no)
        REFERENCES ilac (ilac_no) ON UPDATE CASCADE,
    CONSTRAINT uq_recete_doktor_hasta_ilac_tarih UNIQUE (doktor_no, hasta_kimlik_no, ilac_no, recete_tarihi)
);

CREATE TABLE satis (
    satis_id        AUTOINCREMENT NOT NULL,
    eczane_no       INTEGER     NOT NULL,
    hasta_kimlik_no TEXT(11)    NOT NULL,
    ilac_no         INTEGER     NOT NULL,
    fiyat           CURRENCY    NOT NULL,
    satis_tarihi    DATETIME    NOT NULL,
    CONSTRAINT pk_satis PRIMARY KEY (satis_id),
    CONSTRAINT fk_satis_eczane FOREIGN KEY (eczane_no)
        REFERENCES eczane (eczane_no) ON UPDATE CASCADE,
    CONSTRAINT fk_satis_hasta FOREIGN KEY (hasta_kimlik_no)
        REFERENCES hasta (hasta_kimlik_no) ON UPDATE CASCADE,
    CONSTRAINT fk_satis_ilac FOREIGN KEY (ilac_no)
        REFERENCES ilac (ilac_no) ON UPDATE CASCADE,
    CONSTRAINT uq_satis_eczane_hasta_ilac_tarih UNIQUE (eczane_no, hasta_kimlik_no, ilac_no, satis_tarihi)
);

CREATE TABLE tedarik (
    tedarik_id      AUTOINCREMENT NOT NULL,
    tedarikci_no    INTEGER     NOT NULL,
    eczane_no       INTEGER     NOT NULL,
    ilac_no         INTEGER     NOT NULL,
    miktar          INTEGER     NOT NULL,
    tedarik_tarihi  DATETIME    NOT NULL,
    CONSTRAINT pk_tedarik PRIMARY KEY (tedarik_id),
    CONSTRAINT fk_tedarik_tedarikci FOREIGN KEY (tedarikci_no)
        REFERENCES tedarikci (tedarikci_no) ON UPDATE CASCADE,
    CONSTRAINT fk_tedarik_eczane FOREIGN KEY (eczane_no)
        REFERENCES eczane (eczane_no) ON UPDATE CASCADE,
    CONSTRAINT fk_tedarik_ilac FOREIGN KEY (ilac_no)
        REFERENCES ilac (ilac_no) ON UPDATE CASCADE,
    CONSTRAINT uq_tedarik_tedarikci_eczane_ilac_tarih UNIQUE (tedarikci_no, eczane_no, ilac_no, tedarik_tarihi)
);

-- ---------------------------------------------------------------- 2) CHECK kisitlari
ALTER TABLE hasta ADD CONSTRAINT ck_hasta_kimlik_no CHECK (hasta_kimlik_no LIKE '[1-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]');
ALTER TABLE hasta ADD CONSTRAINT ck_hasta_ad CHECK (ad <> '');
ALTER TABLE hasta ADD CONSTRAINT ck_hasta_yas CHECK (yas BETWEEN 0 AND 130);
ALTER TABLE doktor ADD CONSTRAINT ck_doktor_deneyim_yili CHECK (deneyim_yili BETWEEN 0 AND 65);
ALTER TABLE eczane_telefon ADD CONSTRAINT ck_eczane_telefon_telefon_no CHECK (telefon_no LIKE '0[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]');
ALTER TABLE recete ADD CONSTRAINT ck_recete_miktar CHECK (miktar > 0);
ALTER TABLE satis ADD CONSTRAINT ck_satis_fiyat CHECK (fiyat >= 0);
ALTER TABLE tedarik ADD CONSTRAINT ck_tedarik_miktar CHECK (miktar > 0);

-- ---------------------------------------------------------------- 3) INSERT
-- hasta: 15 satir
INSERT INTO hasta (hasta_kimlik_no, ad, adres, yas) VALUES ('10234567810', 'Ayşe Yılmaz', 'Görükle Mah. Kampüs Cad. No: 3, Nilüfer / Bursa', 21);
INSERT INTO hasta (hasta_kimlik_no, ad, adres, yas) VALUES ('11345678922', 'Mehmet Demir', 'Hamitler Mah. Gül Sok. No: 17, Osmangazi / Bursa', 67);
INSERT INTO hasta (hasta_kimlik_no, ad, adres, yas) VALUES ('12456789034', 'Zeynep Kaya', 'Beşevler Mah. Çiçek Sok. No: 8, Nilüfer / Bursa', 34);
INSERT INTO hasta (hasta_kimlik_no, ad, adres, yas) VALUES ('13567890146', 'Mustafa Çelik', 'Yıldırım Mah. Ankara Yolu No: 45, Yıldırım / Bursa', 52);
INSERT INTO hasta (hasta_kimlik_no, ad, adres, yas) VALUES ('14678901258', 'Elif Şahin', 'Ihlamur Mah. Kestane Sok. No: 2, Nilüfer / Bursa', 8);
INSERT INTO hasta (hasta_kimlik_no, ad, adres, yas) VALUES ('15789012360', 'Ahmet Öztürk', 'Çekirge Mah. Termal Cad. No: 61, Osmangazi / Bursa', 74);
INSERT INTO hasta (hasta_kimlik_no, ad, adres, yas) VALUES ('16890123472', 'Fatma Aydın', 'Ömerbey Mah. Lale Sok. No: 11, Mudanya / Bursa', 45);
INSERT INTO hasta (hasta_kimlik_no, ad, adres, yas) VALUES ('17901234584', 'Emre Arslan', 'Ertuğrul Mah. Uğur Mumcu Bulv. No: 22, Nilüfer / Bursa', 29);
INSERT INTO hasta (hasta_kimlik_no, ad, adres, yas) VALUES ('18012345696', 'Hatice Doğan', 'Kükürtlü Mah. Pınar Sok. No: 6, Osmangazi / Bursa', 81);
INSERT INTO hasta (hasta_kimlik_no, ad, adres, yas) VALUES ('19123456708', 'Burak Koç', 'Özlüce Mah. Sevgi Cad. No: 14, Nilüfer / Bursa', 38);
INSERT INTO hasta (hasta_kimlik_no, ad, adres, yas) VALUES ('20234567810', 'Merve Kurt', 'Dr. Ziya Kaya Mah. Liman Cad. No: 9, Gemlik / Bursa', 26);
INSERT INTO hasta (hasta_kimlik_no, ad, adres, yas) VALUES ('21345678922', 'Hüseyin Özdemir', 'Cuma Mah. Atatürk Bulv. No: 30, İnegöl / Bursa', 59);
INSERT INTO hasta (hasta_kimlik_no, ad, adres, yas) VALUES ('22456789034', 'Selin Aksoy', 'Altınşehir Mah. Gökkuşağı Sok. No: 5, Nilüfer / Bursa', 17);
INSERT INTO hasta (hasta_kimlik_no, ad, adres, yas) VALUES ('23567890146', 'Yusuf Yıldız', 'Emek Mah. Turgut Özal Cad. No: 77, Osmangazi / Bursa', 63);
INSERT INTO hasta (hasta_kimlik_no, ad, adres, yas) VALUES ('24678901258', 'Esra Polat', NULL, 41);

-- doktor: 12 satir
INSERT INTO doktor (doktor_no, ad, uzmanlik_alani, deneyim_yili) VALUES (1, 'Dr. Ali Yılmaz', 'İç Hastalıkları', 18);
INSERT INTO doktor (doktor_no, ad, uzmanlik_alani, deneyim_yili) VALUES (2, 'Dr. Ayşe Kara', 'Kardiyoloji', 22);
INSERT INTO doktor (doktor_no, ad, uzmanlik_alani, deneyim_yili) VALUES (3, 'Dr. Mehmet Öztürk', 'Ortopedi', 12);
INSERT INTO doktor (doktor_no, ad, uzmanlik_alani, deneyim_yili) VALUES (4, 'Dr. Zehra Aksoy', 'Kulak Burun Boğaz', 9);
INSERT INTO doktor (doktor_no, ad, uzmanlik_alani, deneyim_yili) VALUES (5, 'Dr. Can Şimşek', 'Endokrinoloji', 15);
INSERT INTO doktor (doktor_no, ad, uzmanlik_alani, deneyim_yili) VALUES (6, 'Dr. Elif Güneş', 'Aile Hekimliği', 6);
INSERT INTO doktor (doktor_no, ad, uzmanlik_alani, deneyim_yili) VALUES (7, 'Dr. Hasan Çetin', 'Göğüs Hastalıkları', 27);
INSERT INTO doktor (doktor_no, ad, uzmanlik_alani, deneyim_yili) VALUES (8, 'Dr. Gül Erdoğan', 'Psikiyatri', 11);
INSERT INTO doktor (doktor_no, ad, uzmanlik_alani, deneyim_yili) VALUES (9, 'Dr. Murat Koç', 'Enfeksiyon Hastalıkları', 8);
INSERT INTO doktor (doktor_no, ad, uzmanlik_alani, deneyim_yili) VALUES (10, 'Dr. Seda Yavuz', 'Gastroenteroloji', 14);
INSERT INTO doktor (doktor_no, ad, uzmanlik_alani, deneyim_yili) VALUES (11, 'Dr. Oğuz Tekin', 'Nöroloji', 3);
INSERT INTO doktor (doktor_no, ad, uzmanlik_alani, deneyim_yili) VALUES (12, 'Dr. Deniz Uçar', 'Dermatoloji', 0);

-- ilac: 15 satir
INSERT INTO ilac (ilac_no, ticari_ad, formul) VALUES (1, 'Parol 500 mg Tablet', 'Parasetamol 500 mg');
INSERT INTO ilac (ilac_no, ticari_ad, formul) VALUES (2, 'Majezik 100 mg Film Tablet', 'Flurbiprofen 100 mg');
INSERT INTO ilac (ilac_no, ticari_ad, formul) VALUES (3, 'Augmentin BID 1000 mg Tablet', 'Amoksisilin 875 mg + Klavulanik asit 125 mg');
INSERT INTO ilac (ilac_no, ticari_ad, formul) VALUES (4, 'Arveles 25 mg Film Tablet', 'Deksketoprofen 25 mg');
INSERT INTO ilac (ilac_no, ticari_ad, formul) VALUES (5, 'Nexium 40 mg Tablet', 'Esomeprazol 40 mg');
INSERT INTO ilac (ilac_no, ticari_ad, formul) VALUES (6, 'Coraspin 100 mg Tablet', 'Asetilsalisilik asit 100 mg');
INSERT INTO ilac (ilac_no, ticari_ad, formul) VALUES (7, 'Glifor 1000 mg Film Tablet', 'Metformin hidroklorür 1000 mg');
INSERT INTO ilac (ilac_no, ticari_ad, formul) VALUES (8, 'Beloc ZOK 50 mg Tablet', 'Metoprolol süksinat 47,5 mg');
INSERT INTO ilac (ilac_no, ticari_ad, formul) VALUES (9, 'Lustral 50 mg Film Tablet', 'Sertralin 50 mg');
INSERT INTO ilac (ilac_no, ticari_ad, formul) VALUES (10, 'Aerius 5 mg Film Tablet', 'Desloratadin 5 mg');
INSERT INTO ilac (ilac_no, ticari_ad, formul) VALUES (11, 'Cipro 500 mg Film Tablet', 'Siprofloksasin 500 mg');
INSERT INTO ilac (ilac_no, ticari_ad, formul) VALUES (12, 'Ventolin İnhaler 100 mcg', 'Salbutamol 100 mcg / doz');
INSERT INTO ilac (ilac_no, ticari_ad, formul) VALUES (13, 'Euthyrox 50 mcg Tablet', 'Levotiroksin sodyum 50 mcg');
INSERT INTO ilac (ilac_no, ticari_ad, formul) VALUES (14, 'Apranax Forte 550 mg Tablet', 'Naproksen sodyum 550 mg');
INSERT INTO ilac (ilac_no, ticari_ad, formul) VALUES (15, 'Muscoril 4 mg Kapsül', 'Tiyokolşikozid 4 mg');

-- eczane: 15 satir
INSERT INTO eczane (eczane_no, ad, adres) VALUES (1, 'Merkez Şifa Eczanesi', 'Atatürk Cad. No: 14, Osmangazi / Bursa');
INSERT INTO eczane (eczane_no, ad, adres) VALUES (2, 'Görükle Kampüs Eczanesi', 'Sakarya Mah. Üniversite Bulv. No: 42, Nilüfer / Bursa');
INSERT INTO eczane (eczane_no, ad, adres) VALUES (3, 'Nilüfer Park Eczanesi', 'Fethiye Mah. Fatih Sultan Mehmet Bulv. No: 88, Nilüfer / Bursa');
INSERT INTO eczane (eczane_no, ad, adres) VALUES (4, 'Uludağ Hayat Eczanesi', 'İhsaniye Mah. Tuna Cad. No: 19, Nilüfer / Bursa');
INSERT INTO eczane (eczane_no, ad, adres) VALUES (5, 'Yıldırım Sağlık Eczanesi', 'Ankara Yolu Cad. No: 112, Yıldırım / Bursa');
INSERT INTO eczane (eczane_no, ad, adres) VALUES (6, 'Mudanya Sahil Eczanesi', 'Halitpaşa Mah. İskele Meydanı No: 7, Mudanya / Bursa');
INSERT INTO eczane (eczane_no, ad, adres) VALUES (7, 'Çekirge Termal Eczanesi', 'Çekirge Cad. No: 63, Osmangazi / Bursa');
INSERT INTO eczane (eczane_no, ad, adres) VALUES (8, 'Beşevler Derman Eczanesi', 'Beşevler Mah. Bilginler Cad. No: 25, Nilüfer / Bursa');
INSERT INTO eczane (eczane_no, ad, adres) VALUES (9, 'Özlüce Modern Eczanesi', 'Özlüce Mah. Ahmet Taner Kışlalı Bulv. No: 51, Nilüfer / Bursa');
INSERT INTO eczane (eczane_no, ad, adres) VALUES (10, 'Emek Güney Eczanesi', 'Emek Adnan Menderes Mah. Turgut Özal Cad. No: 33, Osmangazi / Bursa');
INSERT INTO eczane (eczane_no, ad, adres) VALUES (11, 'Gemlik Körfez Eczanesi', 'Dr. Ziya Kaya Mah. Orhangazi Cad. No: 18, Gemlik / Bursa');
INSERT INTO eczane (eczane_no, ad, adres) VALUES (12, 'İnegöl Merkez Eczanesi', 'Cuma Mah. Atatürk Bulv. No: 74, İnegöl / Bursa');
INSERT INTO eczane (eczane_no, ad, adres) VALUES (13, 'Kükürtlü Lokman Eczanesi', 'Kükürtlü Cad. No: 29, Osmangazi / Bursa');
INSERT INTO eczane (eczane_no, ad, adres) VALUES (14, 'Ertuğrul Kent Eczanesi', 'Ertuğrul Mah. Uğur Mumcu Bulv. No: 60, Nilüfer / Bursa');
INSERT INTO eczane (eczane_no, ad, adres) VALUES (15, 'Altınşehir Eczanesi', 'Altınşehir Mah. Muammer Aksoy Cad. No: 11, Nilüfer / Bursa');

-- eczane_telefon: 30 satir
INSERT INTO eczane_telefon (eczane_no, telefon_no) VALUES (1, '02242211001');
INSERT INTO eczane_telefon (eczane_no, telefon_no) VALUES (1, '02242211002');
INSERT INTO eczane_telefon (eczane_no, telefon_no) VALUES (2, '02244832001');
INSERT INTO eczane_telefon (eczane_no, telefon_no) VALUES (2, '05324832002');
INSERT INTO eczane_telefon (eczane_no, telefon_no) VALUES (3, '02242453001');
INSERT INTO eczane_telefon (eczane_no, telefon_no) VALUES (3, '02242453002');
INSERT INTO eczane_telefon (eczane_no, telefon_no) VALUES (4, '02242494001');
INSERT INTO eczane_telefon (eczane_no, telefon_no) VALUES (4, '05332494002');
INSERT INTO eczane_telefon (eczane_no, telefon_no) VALUES (5, '02243615001');
INSERT INTO eczane_telefon (eczane_no, telefon_no) VALUES (5, '02243615002');
INSERT INTO eczane_telefon (eczane_no, telefon_no) VALUES (6, '02245446001');
INSERT INTO eczane_telefon (eczane_no, telefon_no) VALUES (6, '05355446002');
INSERT INTO eczane_telefon (eczane_no, telefon_no) VALUES (7, '02242337001');
INSERT INTO eczane_telefon (eczane_no, telefon_no) VALUES (7, '02242337002');
INSERT INTO eczane_telefon (eczane_no, telefon_no) VALUES (8, '02244518001');
INSERT INTO eczane_telefon (eczane_no, telefon_no) VALUES (8, '05364518002');
INSERT INTO eczane_telefon (eczane_no, telefon_no) VALUES (9, '02244139001');
INSERT INTO eczane_telefon (eczane_no, telefon_no) VALUES (9, '02244139002');
INSERT INTO eczane_telefon (eczane_no, telefon_no) VALUES (10, '02242421010');
INSERT INTO eczane_telefon (eczane_no, telefon_no) VALUES (10, '05372421011');
INSERT INTO eczane_telefon (eczane_no, telefon_no) VALUES (11, '02245131101');
INSERT INTO eczane_telefon (eczane_no, telefon_no) VALUES (11, '02245131102');
INSERT INTO eczane_telefon (eczane_no, telefon_no) VALUES (12, '02247151201');
INSERT INTO eczane_telefon (eczane_no, telefon_no) VALUES (12, '05387151202');
INSERT INTO eczane_telefon (eczane_no, telefon_no) VALUES (13, '02242351301');
INSERT INTO eczane_telefon (eczane_no, telefon_no) VALUES (13, '02242351302');
INSERT INTO eczane_telefon (eczane_no, telefon_no) VALUES (14, '02244141401');
INSERT INTO eczane_telefon (eczane_no, telefon_no) VALUES (14, '05394141402');
INSERT INTO eczane_telefon (eczane_no, telefon_no) VALUES (15, '02244121501');
INSERT INTO eczane_telefon (eczane_no, telefon_no) VALUES (15, '02244121502');

-- tedarikci: 12 satir
INSERT INTO tedarikci (tedarikci_no, ad, adres) VALUES (1, 'Bursa Ecza Deposu', 'Demirtaş OSB Mah. Mavi Cad. No: 8, Osmangazi / Bursa');
INSERT INTO tedarikci (tedarikci_no, ad, adres) VALUES (2, 'Marmara İlaç Dağıtım', 'Nilüfer OSB Mah. Kırmızı Cad. No: 21, Nilüfer / Bursa');
INSERT INTO tedarikci (tedarikci_no, ad, adres) VALUES (3, 'Uludağ Sağlık Ürünleri Deposu', 'Minareli Çavuş Mah. İlaç Sok. No: 5, Nilüfer / Bursa');
INSERT INTO tedarikci (tedarikci_no, ad, adres) VALUES (4, 'Anadolu Medikal Ecza Deposu', 'Kayapa Mah. Sanayi Cad. No: 47, Nilüfer / Bursa');
INSERT INTO tedarikci (tedarikci_no, ad, adres) VALUES (5, 'Yeşil Hayat İlaç Lojistik', 'Panayır Mah. İstanbul Yolu Cad. No: 130, Osmangazi / Bursa');
INSERT INTO tedarikci (tedarikci_no, ad, adres) VALUES (6, 'Gemlik Körfez Ecza Deposu', 'Hamidiye Mah. Liman Cad. No: 12, Gemlik / Bursa');
INSERT INTO tedarikci (tedarikci_no, ad, adres) VALUES (7, 'İnegöl Sağlık Dağıtım', 'Sinanbey Mah. Bursa Cad. No: 66, İnegöl / Bursa');
INSERT INTO tedarikci (tedarikci_no, ad, adres) VALUES (8, 'Ege Marmara Ecza Deposu', 'İhsaniye Mah. Lefkoşe Cad. No: 9, Nilüfer / Bursa');
INSERT INTO tedarikci (tedarikci_no, ad, adres) VALUES (9, 'Kent Farma Dağıtım', 'Yenidoğan Mah. Yalova Yolu No: 210, Osmangazi / Bursa');
INSERT INTO tedarikci (tedarikci_no, ad, adres) VALUES (10, 'Mudanya İlaç Tedarik', 'Güzelyalı Mah. Sahil Yolu No: 3, Mudanya / Bursa');
INSERT INTO tedarikci (tedarikci_no, ad, adres) VALUES (11, 'Nilüfer Ecza Lojistik', 'Görükle Mah. Organize Sanayi Cad. No: 15, Nilüfer / Bursa');
INSERT INTO tedarikci (tedarikci_no, ad, adres) VALUES (12, 'Yıldırım Medikal Depo', 'Millet Mah. Ankara Yolu No: 300, Yıldırım / Bursa');

-- muayene: 25 satir
INSERT INTO muayene (muayene_id, doktor_no, hasta_kimlik_no, muayene_tarihi) VALUES (1, 1, '10234567810', #2026-09-02#);
INSERT INTO muayene (muayene_id, doktor_no, hasta_kimlik_no, muayene_tarihi) VALUES (2, 2, '11345678922', #2026-09-03#);
INSERT INTO muayene (muayene_id, doktor_no, hasta_kimlik_no, muayene_tarihi) VALUES (3, 3, '11345678922', #2026-09-17#);
INSERT INTO muayene (muayene_id, doktor_no, hasta_kimlik_no, muayene_tarihi) VALUES (4, 4, '12456789034', #2026-09-05#);
INSERT INTO muayene (muayene_id, doktor_no, hasta_kimlik_no, muayene_tarihi) VALUES (5, 5, '13567890146', #2026-09-08#);
INSERT INTO muayene (muayene_id, doktor_no, hasta_kimlik_no, muayene_tarihi) VALUES (6, 6, '14678901258', #2026-09-10#);
INSERT INTO muayene (muayene_id, doktor_no, hasta_kimlik_no, muayene_tarihi) VALUES (7, 1, '15789012360', #2026-09-12#);
INSERT INTO muayene (muayene_id, doktor_no, hasta_kimlik_no, muayene_tarihi) VALUES (8, 7, '15789012360', #2026-10-01#);
INSERT INTO muayene (muayene_id, doktor_no, hasta_kimlik_no, muayene_tarihi) VALUES (9, 8, '16890123472', #2026-09-15#);
INSERT INTO muayene (muayene_id, doktor_no, hasta_kimlik_no, muayene_tarihi) VALUES (10, 9, '17901234584', #2026-09-18#);
INSERT INTO muayene (muayene_id, doktor_no, hasta_kimlik_no, muayene_tarihi) VALUES (11, 10, '18012345696', #2026-09-20#);
INSERT INTO muayene (muayene_id, doktor_no, hasta_kimlik_no, muayene_tarihi) VALUES (12, 2, '18012345696', #2026-10-06#);
INSERT INTO muayene (muayene_id, doktor_no, hasta_kimlik_no, muayene_tarihi) VALUES (13, 3, '18012345696', #2026-10-27#);
INSERT INTO muayene (muayene_id, doktor_no, hasta_kimlik_no, muayene_tarihi) VALUES (14, 4, '19123456708', #2026-09-24#);
INSERT INTO muayene (muayene_id, doktor_no, hasta_kimlik_no, muayene_tarihi) VALUES (15, 5, '20234567810', #2026-09-28#);
INSERT INTO muayene (muayene_id, doktor_no, hasta_kimlik_no, muayene_tarihi) VALUES (16, 6, '21345678922', #2026-10-02#);
INSERT INTO muayene (muayene_id, doktor_no, hasta_kimlik_no, muayene_tarihi) VALUES (17, 7, '23567890146', #2026-10-05#);
INSERT INTO muayene (muayene_id, doktor_no, hasta_kimlik_no, muayene_tarihi) VALUES (18, 1, '10234567810', #2026-10-08#);
INSERT INTO muayene (muayene_id, doktor_no, hasta_kimlik_no, muayene_tarihi) VALUES (19, 8, '12456789034', #2026-10-12#);
INSERT INTO muayene (muayene_id, doktor_no, hasta_kimlik_no, muayene_tarihi) VALUES (20, 9, '13567890146', #2026-10-15#);
INSERT INTO muayene (muayene_id, doktor_no, hasta_kimlik_no, muayene_tarihi) VALUES (21, 10, '16890123472', #2026-10-19#);
INSERT INTO muayene (muayene_id, doktor_no, hasta_kimlik_no, muayene_tarihi) VALUES (22, 2, '19123456708', #2026-10-22#);
INSERT INTO muayene (muayene_id, doktor_no, hasta_kimlik_no, muayene_tarihi) VALUES (23, 5, '21345678922', #2026-10-29#);
INSERT INTO muayene (muayene_id, doktor_no, hasta_kimlik_no, muayene_tarihi) VALUES (24, 4, '23567890146', #2026-11-03#);
INSERT INTO muayene (muayene_id, doktor_no, hasta_kimlik_no, muayene_tarihi) VALUES (25, 1, '11345678922', #2026-11-10#);

-- recete: 27 satir
INSERT INTO recete (recete_id, doktor_no, hasta_kimlik_no, ilac_no, recete_tarihi, miktar) VALUES (1, 1, '10234567810', 1, #2026-09-03#, 2);
INSERT INTO recete (recete_id, doktor_no, hasta_kimlik_no, ilac_no, recete_tarihi, miktar) VALUES (2, 2, '11345678922', 6, #2026-09-04#, 3);
INSERT INTO recete (recete_id, doktor_no, hasta_kimlik_no, ilac_no, recete_tarihi, miktar) VALUES (3, 2, '11345678922', 8, #2026-09-04#, 2);
INSERT INTO recete (recete_id, doktor_no, hasta_kimlik_no, ilac_no, recete_tarihi, miktar) VALUES (4, 4, '12456789034', 10, #2026-09-06#, 1);
INSERT INTO recete (recete_id, doktor_no, hasta_kimlik_no, ilac_no, recete_tarihi, miktar) VALUES (5, 5, '13567890146', 7, #2026-09-09#, 3);
INSERT INTO recete (recete_id, doktor_no, hasta_kimlik_no, ilac_no, recete_tarihi, miktar) VALUES (6, 5, '13567890146', 13, #2026-09-09#, 2);
INSERT INTO recete (recete_id, doktor_no, hasta_kimlik_no, ilac_no, recete_tarihi, miktar) VALUES (7, 6, '14678901258', 1, #2026-09-11#, 1);
INSERT INTO recete (recete_id, doktor_no, hasta_kimlik_no, ilac_no, recete_tarihi, miktar) VALUES (8, 1, '15789012360', 5, #2026-09-13#, 2);
INSERT INTO recete (recete_id, doktor_no, hasta_kimlik_no, ilac_no, recete_tarihi, miktar) VALUES (9, 8, '16890123472', 9, #2026-09-16#, 3);
INSERT INTO recete (recete_id, doktor_no, hasta_kimlik_no, ilac_no, recete_tarihi, miktar) VALUES (10, 3, '11345678922', 2, #2026-09-18#, 1);
INSERT INTO recete (recete_id, doktor_no, hasta_kimlik_no, ilac_no, recete_tarihi, miktar) VALUES (11, 3, '11345678922', 15, #2026-09-18#, 2);
INSERT INTO recete (recete_id, doktor_no, hasta_kimlik_no, ilac_no, recete_tarihi, miktar) VALUES (12, 9, '17901234584', 11, #2026-09-19#, 1);
INSERT INTO recete (recete_id, doktor_no, hasta_kimlik_no, ilac_no, recete_tarihi, miktar) VALUES (13, 10, '18012345696', 5, #2026-09-21#, 2);
INSERT INTO recete (recete_id, doktor_no, hasta_kimlik_no, ilac_no, recete_tarihi, miktar) VALUES (14, 4, '19123456708', 3, #2026-09-25#, 1);
INSERT INTO recete (recete_id, doktor_no, hasta_kimlik_no, ilac_no, recete_tarihi, miktar) VALUES (15, 5, '20234567810', 13, #2026-09-29#, 2);
INSERT INTO recete (recete_id, doktor_no, hasta_kimlik_no, ilac_no, recete_tarihi, miktar) VALUES (16, 7, '15789012360', 12, #2026-10-02#, 2);
INSERT INTO recete (recete_id, doktor_no, hasta_kimlik_no, ilac_no, recete_tarihi, miktar) VALUES (17, 6, '21345678922', 2, #2026-10-03#, 1);
INSERT INTO recete (recete_id, doktor_no, hasta_kimlik_no, ilac_no, recete_tarihi, miktar) VALUES (18, 7, '23567890146', 12, #2026-10-06#, 1);
INSERT INTO recete (recete_id, doktor_no, hasta_kimlik_no, ilac_no, recete_tarihi, miktar) VALUES (19, 2, '18012345696', 6, #2026-10-07#, 3);
INSERT INTO recete (recete_id, doktor_no, hasta_kimlik_no, ilac_no, recete_tarihi, miktar) VALUES (20, 1, '10234567810', 3, #2026-10-09#, 1);
INSERT INTO recete (recete_id, doktor_no, hasta_kimlik_no, ilac_no, recete_tarihi, miktar) VALUES (21, 8, '12456789034', 9, #2026-10-13#, 2);
INSERT INTO recete (recete_id, doktor_no, hasta_kimlik_no, ilac_no, recete_tarihi, miktar) VALUES (22, 9, '13567890146', 3, #2026-10-16#, 1);
INSERT INTO recete (recete_id, doktor_no, hasta_kimlik_no, ilac_no, recete_tarihi, miktar) VALUES (23, 10, '16890123472', 5, #2026-10-20#, 1);
INSERT INTO recete (recete_id, doktor_no, hasta_kimlik_no, ilac_no, recete_tarihi, miktar) VALUES (24, 2, '19123456708', 8, #2026-10-23#, 2);
INSERT INTO recete (recete_id, doktor_no, hasta_kimlik_no, ilac_no, recete_tarihi, miktar) VALUES (25, 3, '18012345696', 4, #2026-10-28#, 1);
INSERT INTO recete (recete_id, doktor_no, hasta_kimlik_no, ilac_no, recete_tarihi, miktar) VALUES (26, 5, '21345678922', 7, #2026-10-30#, 3);
INSERT INTO recete (recete_id, doktor_no, hasta_kimlik_no, ilac_no, recete_tarihi, miktar) VALUES (27, 1, '11345678922', 6, #2026-11-11#, 2);

-- satis: 22 satir
INSERT INTO satis (satis_id, eczane_no, hasta_kimlik_no, ilac_no, fiyat, satis_tarihi) VALUES (1, 1, '10234567810', 1, 145.50, #2026-09-04#);
INSERT INTO satis (satis_id, eczane_no, hasta_kimlik_no, ilac_no, fiyat, satis_tarihi) VALUES (2, 1, '11345678922', 6, 210.00, #2026-09-05#);
INSERT INTO satis (satis_id, eczane_no, hasta_kimlik_no, ilac_no, fiyat, satis_tarihi) VALUES (3, 2, '11345678922', 8, 185.00, #2026-09-05#);
INSERT INTO satis (satis_id, eczane_no, hasta_kimlik_no, ilac_no, fiyat, satis_tarihi) VALUES (4, 2, '12456789034', 10, 95.00, #2026-09-07#);
INSERT INTO satis (satis_id, eczane_no, hasta_kimlik_no, ilac_no, fiyat, satis_tarihi) VALUES (5, 3, '13567890146', 7, 320.00, #2026-09-10#);
INSERT INTO satis (satis_id, eczane_no, hasta_kimlik_no, ilac_no, fiyat, satis_tarihi) VALUES (6, 3, '13567890146', 13, 175.50, #2026-09-10#);
INSERT INTO satis (satis_id, eczane_no, hasta_kimlik_no, ilac_no, fiyat, satis_tarihi) VALUES (7, 4, '14678901258', 1, 145.50, #2026-09-12#);
INSERT INTO satis (satis_id, eczane_no, hasta_kimlik_no, ilac_no, fiyat, satis_tarihi) VALUES (8, 4, '15789012360', 5, 260.00, #2026-09-14#);
INSERT INTO satis (satis_id, eczane_no, hasta_kimlik_no, ilac_no, fiyat, satis_tarihi) VALUES (9, 5, '16890123472', 9, 410.00, #2026-09-17#);
INSERT INTO satis (satis_id, eczane_no, hasta_kimlik_no, ilac_no, fiyat, satis_tarihi) VALUES (10, 5, '11345678922', 2, 130.00, #2026-09-19#);
INSERT INTO satis (satis_id, eczane_no, hasta_kimlik_no, ilac_no, fiyat, satis_tarihi) VALUES (11, 6, '11345678922', 15, 290.00, #2026-09-19#);
INSERT INTO satis (satis_id, eczane_no, hasta_kimlik_no, ilac_no, fiyat, satis_tarihi) VALUES (12, 6, '17901234584', 11, 165.00, #2026-09-20#);
INSERT INTO satis (satis_id, eczane_no, hasta_kimlik_no, ilac_no, fiyat, satis_tarihi) VALUES (13, 7, '18012345696', 5, 260.00, #2026-09-22#);
INSERT INTO satis (satis_id, eczane_no, hasta_kimlik_no, ilac_no, fiyat, satis_tarihi) VALUES (14, 7, '19123456708', 3, 190.00, #2026-09-26#);
INSERT INTO satis (satis_id, eczane_no, hasta_kimlik_no, ilac_no, fiyat, satis_tarihi) VALUES (15, 8, '20234567810', 13, 175.50, #2026-09-30#);
INSERT INTO satis (satis_id, eczane_no, hasta_kimlik_no, ilac_no, fiyat, satis_tarihi) VALUES (16, 8, '15789012360', 12, 340.00, #2026-10-03#);
INSERT INTO satis (satis_id, eczane_no, hasta_kimlik_no, ilac_no, fiyat, satis_tarihi) VALUES (17, 9, '21345678922', 2, 130.00, #2026-10-04#);
INSERT INTO satis (satis_id, eczane_no, hasta_kimlik_no, ilac_no, fiyat, satis_tarihi) VALUES (18, 9, '18012345696', 6, 210.00, #2026-10-08#);
INSERT INTO satis (satis_id, eczane_no, hasta_kimlik_no, ilac_no, fiyat, satis_tarihi) VALUES (19, 10, '10234567810', 3, 190.00, #2026-10-10#);
INSERT INTO satis (satis_id, eczane_no, hasta_kimlik_no, ilac_no, fiyat, satis_tarihi) VALUES (20, 10, '12456789034', 9, 410.00, #2026-10-14#);
INSERT INTO satis (satis_id, eczane_no, hasta_kimlik_no, ilac_no, fiyat, satis_tarihi) VALUES (21, 11, '13567890146', 3, 190.00, #2026-10-17#);
INSERT INTO satis (satis_id, eczane_no, hasta_kimlik_no, ilac_no, fiyat, satis_tarihi) VALUES (22, 12, '11345678922', 6, 210.00, #2026-11-12#);

-- tedarik: 46 satir
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (1, 1, 1, 1, 200, #2026-08-03#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (2, 1, 1, 2, 120, #2026-08-03#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (3, 1, 2, 1, 150, #2026-08-10#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (4, 1, 3, 3, 60, #2026-08-17#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (5, 2, 2, 4, 80, #2026-08-05#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (6, 2, 4, 5, 90, #2026-08-12#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (7, 2, 5, 1, 180, #2026-08-19#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (8, 2, 6, 6, 100, #2026-09-02#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (9, 3, 3, 7, 70, #2026-08-07#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (10, 3, 7, 8, 50, #2026-08-21#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (11, 3, 8, 2, 110, #2026-09-04#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (12, 4, 4, 9, 40, #2026-08-14#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (13, 4, 9, 10, 65, #2026-08-28#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (14, 4, 10, 1, 220, #2026-09-11#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (15, 5, 5, 11, 45, #2026-08-09#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (16, 5, 11, 3, 55, #2026-08-30#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (17, 6, 6, 12, 30, #2026-08-16#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (18, 6, 11, 6, 75, #2026-09-06#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (19, 7, 12, 13, 85, #2026-08-23#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (20, 7, 12, 1, 160, #2026-09-13#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (21, 8, 13, 4, 95, #2026-08-25#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (22, 8, 14, 5, 60, #2026-09-15#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (23, 9, 15, 7, 50, #2026-09-01#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (24, 9, 1, 9, 35, #2026-10-06#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (25, 10, 6, 2, 140, #2026-10-13#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (26, 10, 7, 1, 190, #2026-10-20#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (27, 11, 8, 11, 40, #2026-11-03#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (28, 11, 2, 12, 25, #2026-11-17#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (29, 1, 1, 6, 40, #2026-09-01#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (30, 2, 2, 8, 30, #2026-09-01#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (31, 3, 2, 10, 25, #2026-09-03#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (32, 4, 3, 13, 35, #2026-09-06#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (33, 5, 4, 1, 80, #2026-09-08#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (34, 6, 5, 2, 50, #2026-09-15#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (35, 7, 5, 9, 20, #2026-09-13#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (36, 8, 6, 11, 30, #2026-09-16#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (37, 9, 6, 15, 25, #2026-09-15#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (38, 10, 7, 3, 40, #2026-09-22#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (39, 11, 7, 5, 45, #2026-09-18#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (40, 1, 8, 12, 20, #2026-09-29#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (41, 2, 8, 13, 35, #2026-09-26#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (42, 3, 9, 2, 60, #2026-09-30#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (43, 4, 9, 6, 50, #2026-10-04#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (44, 5, 10, 3, 30, #2026-10-06#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (45, 6, 10, 9, 25, #2026-10-10#);
INSERT INTO tedarik (tedarik_id, tedarikci_no, eczane_no, ilac_no, miktar, tedarik_tarihi) VALUES (46, 7, 12, 6, 45, #2026-11-08#);