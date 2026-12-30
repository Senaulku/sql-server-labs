# Lab 4: Filtreleme ve Özetleme

**Ne yaptık:** On beş soruda metin kalıpları, aralıklar ve özet fonksiyonlarıyla çalıştık.

**Neden:** Gerçek sorular çoğunlukla "kaç tane, en çok, ortalama" diye sorulur.

## Nasıl çalışıyor

- `LIKE 'M____'` M ile başlayan beş harfli soyadlarını, `'[M-P]%'` M ile P arasındakileri bulur.
- `COUNT(*)` bütün satırları, `COUNT(phone)` yalnızca telefonu dolu olanları sayar. Tek sorguda ikisi de alınabilir.
- Net tutar `quantity * list_price * (1 - discount)` ile hesaplandı.
- 12. soruda önce ortalama bulundu, sonra bu değer ikinci sorguda kullanıldı. Aynı işin alt sorguyla yapılışı 6. labda.
- 13–15. sorular veriyi değiştirir. Yeni siparişin numarası temiz veri tabanında 1616 olur.

## Sonuç

Kod: [`queries.sql`](queries.sql). Örneğin 2018 model yol bisikletlerinin ortalama fiyatı 3211,80 ve bunun üzerinde 13 ürün var.
