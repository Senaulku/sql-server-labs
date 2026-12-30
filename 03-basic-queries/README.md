# Lab 3: Temel Sorgular

**Ne yaptık:** BikeStores üzerinde on soruda veri okuduk, ekledik, güncelledik ve sildik.

**Neden:** Veriyi değiştiren bir komut geri alınamayabilir. Bu yüzden her değişiklikten önce ve sonra kontrol sorgusu yazdık.

## Nasıl çalışıyor

- `AND` ile `OR` birlikte kullanıldığında parantez gerekir, yoksa koşul başka bir anlama gelir.
- `NULL` bir değer değildir, `= NULL` çalışmaz. `IS NULL` kullanılır.
- Tablolar bu labda `JOIN` yerine `FROM` içinde virgülle yazılıp `WHERE` ile eşleştirildi. `JOIN` 5. labda geliyor.
- `UPDATE` komutuna `phone IS NULL` koşulu eklendi. Komut ikinci kez çalışırsa hiçbir satır değişmez.

## Sonuç

Kod: [`queries.sql`](queries.sql). Son soru, 3 numaralı mağazanın bekleyen ve reddedilen 27 siparişini siler.
