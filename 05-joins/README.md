# Lab 5: JOIN Türleri

**Ne yaptık:** On soruda tabloları farklı JOIN türleriyle birleştirdik.

**Neden:** Hangi JOIN türünün seçildiği, eşi olmayan satırların sonuçta görünüp görünmeyeceğini belirler.

## Nasıl çalışıyor

- `INNER JOIN` yalnızca eşleşenleri getirir.
- `LEFT JOIN ... WHERE ... IS NULL` eşi **olmayanları** bulur: hiç sipariş edilmemiş çocuk bisikletleri gibi.
- 6 ve 7. sorularda koşul `WHERE` yerine `ON` içine yazıldı. `WHERE` içine yazılsaydı eşi olmayan satırlar elenirdi.
- `SELF JOIN` ile siparişler tablosu kendisiyle birleştirildi ve iki yıl üst üste alışveriş yapan müşteriler bulundu.

## Sonuç

Kod: [`queries.sql`](queries.sql). Örneğin 7. soruda o gün siparişi olmayan mağaza da `NULL` değerlerle listede kalır.
