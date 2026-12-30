# Lab 1: Varlık-İlişki Diyagramı

**Ne yaptık:** Bir fizik tedavi merkezinin hikâyesinden veri tabanı tasarladık: önce diyagram, sonra tablolar.

**Neden:** Kod yazmadan önce hangi bilginin nerede duracağına karar vermek gerekir. Yanlış kurulan bir ilişki sonradan her sorguyu zorlaştırır.

## Nasıl çalışıyor

- **Zayıf varlık:** "5. seans" ancak hangi programa ait olduğu bilinirse anlamlı. Bu yüzden `Seans` tablosunun anahtarı `(Program_id, Seans_no)`.
- **N:M ilişki:** Bir hasta birçok programa, bir program birçok hastaya sahip olabilir. `Hasta_Program` bu ikisini bağlar, kabul tarihini ve iyileşme düzeyini de tutar.
- **Öz yinelemeli ilişki:** Süpervizör de bir fizyoterapisttir, bu yüzden tablo kendisine bağlanır.
- **Çok değerli nitelik:** Uzmanlık alanları ayrı bir tabloya taşındı.
- **Karşılıklı bağımlılık:** Klinik sorumlusuna, fizyoterapist kliniğine bağlı. Yabancı anahtarlar bu yüzden tablolar oluşturulduktan sonra `ALTER TABLE` ile eklendi.

## Sonuç

![Varlık-ilişki diyagramı](er-diagram.jpg)

[`schema.sql`](schema.sql) diyagramın SQL karşılığıdır. Diyagramda `varchar` olan bazı kimlik sütunları SQL tarafında `INT` olarak tanımlandı.
