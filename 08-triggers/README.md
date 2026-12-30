# Lab 8: Tetikleyiciler

**Ne yaptık:** On tetikleyici yazdık: kayıt tutan, kural denetleyen ve tabloları güncel tutan.

**Neden:** Tetikleyici, veri hangi yoldan değişirse değişsin çalışır. Kimsenin hatırlamasına gerek kalmaz.

## Nasıl çalışıyor

- `inserted` ve `deleted` tabloları değişen satırların yeni ve eski halini verir.
- Tek komut birçok satırı değiştirebilir. Bu yüzden tetikleyiciler tek değer okumak yerine bu tablolarla `JOIN` yapar ve adetleri `SUM` ile toplar.
- `THROW` işlemin tamamını geri alır: üç üründen biri bile eksi stoğa düşerse hiçbiri güncellenmez.
- `INSTEAD OF DELETE`, siparişi olan mağazanın silinmesini engeller.
- Sipariş kalemi silinince stok geri eklenir, reddedilen sipariş yeniden açılınca stok düşülür.

## Sonuç

Kod: [`triggers.sql`](triggers.sql). Testler sırayla ve temiz bir BikeStores üzerinde çalıştırılmalı.
