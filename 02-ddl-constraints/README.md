# Lab 2: Tablolar ve Kısıtlar

**Ne yaptık:** Kamp ekipmanı kiralayan bir firmanın dokuz tablosunu verilen diyagramdan SQL ile kurduk.

**Neden:** Birincil ve yabancı anahtarlar yanlış verinin girmesini baştan engeller. Örneğin olmayan bir ekipman kiralanamaz.

## Nasıl çalışıyor

- Önce tablolar kısıtsız oluşturuldu, sonra anahtarlar `ALTER TABLE` ile eklendi. Böylece tabloların sırası sorun olmadı.
- `Birim` tablosunun anahtarı `(EkipmanID, BirimNo)`: aynı üründen birden çok adet var ve her adedin kendi numarası bulunuyor.
- `Kiralama` tablosu bu anahtara iki sütunla birden bağlanır.
- `Depo` ile `Calisan` birbirine bağlı: çalışanın deposu, deponun da sorumlusu var.

## Sonuç

[`camp_rental.sql`](camp_rental.sql) veri tabanını, dokuz tabloyu, dokuz birincil anahtarı ve on bir yabancı anahtarı oluşturur.
