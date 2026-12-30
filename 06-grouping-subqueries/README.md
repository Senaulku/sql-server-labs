# Lab 6: Gruplama ve Alt Sorgular

**Ne yaptık:** On soruda veriyi gruplayıp özetledik ve alt sorgular kullandık.

**Neden:** Mağaza, kategori ya da personel bazında rapor üretmek için satırları gruplamak gerekir.

## Nasıl çalışıyor

- `WHERE` satırları gruplamadan önce, `HAVING` grupları sonra süzer.
- `LEFT JOIN` ve `ISNULL` birlikte kullanıldığında hiç satışı olmayan personel de 0 ciroyla görünür.
- `CASE` ile ürünler Ekonomik, Orta ve Üst segmentlere ayrıldı.
- `NOT EXISTS`, 2 numaralı mağazada hiç satılmamış ürünleri bulur.
- `INSERT INTO ... SELECT` bir sorgunun sonucunu doğrudan özet tablosuna yazar.

## Sonuç

Kod: [`queries.sql`](queries.sql). Son soru `sales.kategori_satis_ozeti` tablosunu oluşturup altı kategoriyle doldurur.
