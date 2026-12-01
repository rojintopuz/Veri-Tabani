-- ============================================================================
-- Dosya   : eczane_s5_sorgular.sql
-- Aciklama: Eczane VTYS - Soru 5 sorgulari (3 SELECT, 3 DELETE, 3 UPDATE)
--           Makro her sorguyu "-- @" satirindaki adla Access'e KAYITLI SORGU
--           olarak ekler; calistirmaz. Sorgular gezinti bolmesinden acilir.
-- ============================================================================

-- @S5_SELECT_1_son_muayeneler
-- 15 Ekim 2026 ve sonrasindaki muayeneler: hasta ve doktor adiyla (3 tablo JOIN)
SELECT m.muayene_id, h.ad AS hasta_adi, d.ad AS doktor_adi, d.uzmanlik_alani, m.muayene_tarihi
FROM (muayene AS m INNER JOIN hasta AS h ON m.hasta_kimlik_no = h.hasta_kimlik_no)
     INNER JOIN doktor AS d ON m.doktor_no = d.doktor_no
WHERE m.muayene_tarihi >= #2026-10-15#
ORDER BY m.muayene_tarihi, m.muayene_id;

-- @S5_SELECT_2_cok_recete_yazan_doktorlar
-- En az 3 recete yazmis doktorlar (GROUP BY + HAVING)
SELECT d.doktor_no, d.ad, COUNT(r.recete_id) AS recete_sayisi
FROM doktor AS d INNER JOIN recete AS r ON d.doktor_no = r.doktor_no
GROUP BY d.doktor_no, d.ad
HAVING COUNT(r.recete_id) >= 3
ORDER BY COUNT(r.recete_id) DESC, d.doktor_no;

-- @S5_SELECT_3_hic_tedarik_edilmemis_ilaclar
-- Hicbir tedarikciden hic tedarik edilmemis ilaclar (alt sorgu, NOT IN)
SELECT i.ilac_no, i.ticari_ad
FROM ilac AS i
WHERE i.ilac_no NOT IN (SELECT t.ilac_no FROM tedarik AS t)
ORDER BY i.ilac_no;

-- @S5_DELETE_1_eczane_telefonu_sil
-- 1 numarali eczanenin ikinci telefonu artik kullanilmiyor
DELETE FROM eczane_telefon
WHERE eczane_no = 1 AND telefon_no = '02242211002';

-- @S5_DELETE_2_kaydi_olmayan_hastayi_sil
-- Hic muayene, recete ve satis kaydi olmayan hasta (Selin Aksoy) siliniyor
DELETE FROM hasta
WHERE hasta_kimlik_no = '22456789034';

-- @S5_DELETE_3_eski_tedarikleri_sil
-- 5 Agustos 2026 oncesindeki eski tedarik kayitlari siliniyor
DELETE FROM tedarik
WHERE tedarik_tarihi < #2026-08-05#;

-- @S5_UPDATE_1_ekim_satislarina_zam
-- 1 Ekim 2026 ve sonrasindaki satislara %10 fiyat guncellemesi
UPDATE satis SET fiyat = fiyat * 1.1
WHERE satis_tarihi >= #2026-10-01#;

-- @S5_UPDATE_2_aktif_doktor_deneyimi
-- En az bir muayenesi olan doktorlarin deneyim yili 1 artirilir (alt sorgu)
UPDATE doktor SET deneyim_yili = deneyim_yili + 1
WHERE doktor_no IN (SELECT doktor_no FROM muayene);

-- @S5_UPDATE_3_hasta_adres_degisikligi
-- Ayse Yilmaz tasindi: adres guncellemesi
UPDATE hasta SET adres = 'Fethiye Mah. Lale Sok. No: 12, Nilüfer / Bursa'
WHERE hasta_kimlik_no = '10234567810';
