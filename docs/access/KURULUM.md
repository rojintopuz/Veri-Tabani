# Eczane VTYS – Access dosyasını oluşturma (Soru 4 ve Soru 5)

Bu klasördeki makro, `eczane_vtys.accdb` dosyasını yaklaşık 2 dakikada kurar. Windows'ta Microsoft Access gerekir. Mac'te Access yoktur; okul bilgisayarı ya da Windows'lu bir arkadaş kullanılmalı.

## Klasördeki dosyalar

| Dosya | İçerik |
|---|---|
| `eczane_access.sql` | 10 CREATE TABLE, 8 CHECK kısıtı, 219 INSERT (PostgreSQL'deki verinin aynısı) |
| `eczane_s5_sorgular.sql` | Soru 5: 3 SELECT, 3 DELETE, 3 UPDATE |
| `EczaneKurulum.bas` | Bu iki dosyayı çalıştıran VBA makrosu |

## Adımlar

1. Klasörü ZIP'ten çıkarın, örneğin Masaüstü\eczane_access içine. ZIP'in içinden doğrudan çalışmaz.
2. Access'i açın → **Boş veritabanı**. Dosya adı `eczane_vtys.accdb` olsun ve **bu klasöre** kaydedilsin. Klasörü sağdaki klasör simgesiyle seçin.
3. Access otomatik olarak "Tablo1" açar. Kaydetmeden kapatın.
4. Üstte sarı **Güvenlik Uyarısı** çıkarsa **İçeriği Etkinleştir**'e basın.
5. **Alt + F11** ile VBA penceresini açın → **File → Import File…** → `EczaneKurulum.bas` dosyasını seçin.
6. Soldaki "Modules" altında `EczaneKurulum` modülünü açın. İmleci `Public Sub EczaneKur()` satırının içine koyup **F5**'e basın.
7. Şu mesaj gelmeli: **Başarılı komut: 237 – Hatalı komut: 0 – Kayıtlı sorgu (S5): 9**
8. VBA penceresini kapatın. Solda 10 tablo ve 9 `S5_...` sorgusu görünür. **Ctrl + S** ile kaydedin.

## Rapor için ekran görüntüleri

- **Soru 4:**
  - Her tablonun **Veri Sayfası Görünümü**: tabloya çift tıklayın.
  - **Tasarım Görünümü**: veri tiplerini gösterir.
  - **Veritabanı Araçları → İlişkiler → Tüm İlişkiler**: ilişki diyagramı. Kutuları düzenleyip ekran görüntüsünü alın.
  - İsteğe bağlı, CREATE komutunu Access içinde göstermek için: **Oluştur → Sorgu Tasarımı → SQL görünümü**. Buraya `eczane_access.sql` dosyasından tek bir CREATE ya da INSERT komutu yapıştırıp görüntüsünü alın. Çalıştırmanız gerekmez.
- **Soru 5:**
  - Her `S5_...` sorgusuna sağ tıklayın → **SQL Görünümü** ekranını alın.
  - SELECT sorgularını çift tıklayıp sonuç ekranını alın.
  - **DELETE/UPDATE sorgularını teslim edilecek dosyada çalıştırmayın.** Önce dosyanın bir kopyasını oluşturun (`deneme.accdb`). Sorguları o kopyada çalıştırın ve "x satır silinecek/güncellenecek" uyarısının ekranını alın. Teslim edilen dosyada veri eksiksiz kalmalı; hoca sorguları kendisi çalıştırabilsin.

## Sorun çıkarsa

- **"Dosya bulunamadı"**: `.accdb` ile `.sql` dosyaları aynı klasörde değil.
- **"User-defined type not defined" (DAO.Database)**: VBA penceresinde **Tools → References** menüsünü açın. Orada **Microsoft Office 16.0 Access database engine Object Library** seçeneğini işaretleyin.
- **Hatalı komut sayısı 0 değilse**: VBA penceresinde **Ctrl + G** ile hata listesini görün ve ekran görüntüsünü bana gönderin.
- **Baştan kurmak için**: `EczaneTemizle` makrosunu (F5) çalıştırın, ardından tekrar `EczaneKur`.

## Not

PostgreSQL sürümündeki `tedarik_denetim` tablosu ve tetikleyiciler (trigger) Access'e alınmadı, çünkü Access SQL'de trigger yoktur. Bu iş kuralları PostgreSQL + Flask sürümünde çalışıyor.
