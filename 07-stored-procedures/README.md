# Lab 7: Saklı Yordamlar

**Ne yaptık:** On saklı yordam yazdık ve her birini test koduyla denedik.

**Neden:** Aynı iş her yerde yeniden yazılmasın, kurallar tek yerde dursun diye. Örneğin stoktan fazla ürün satılmasını yordamın kendisi engeller.

## Nasıl çalışıyor

- Sonuç üç yolla döner: tablo, `OUTPUT` parametresi ve `RETURN` kodu.
- Hatalı girdi `THROW` ile numaralı hata üretir. Çağıran kod hatayı bu numaradan tanır.
- `usp_KategoriSatisRaporu` parametresi `NULL` ise o filtreyi uygulamaz. Tek yordam dört farklı rapor verir.
- `usp_KalemSil` ve `usp_KalemEkle` iki tabloyu birden değiştirir. İşlem transaction içinde yapılır: bir adım başarısız olursa hepsi geri alınır.

## Sonuç

Kod: [`procedures.sql`](procedures.sql). Testler önceki soruların sonucuna bağlı olduğu için dosya baştan sona, sırayla çalıştırılmalı.
