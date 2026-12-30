# SQL Server Lab Çalışmaları

> **EN:** Eight weekly SQL Server (T-SQL) lab exercises: ER design, DDL and constraints, queries, joins, grouping, stored procedures and triggers. Database Management Systems Lab, ESOGÜ Computer Engineering, Fall 2026.

ESOGÜ Bilgisayar Mühendisliği · Veri Tabanı Yönetim Sistemleri Lab. · 2026-27 Güz · Sena Ülkü

Basit bir tablo tasarımından tetikleyicilere kadar sekiz haftalık çalışma. Her klasörde kod ve ne yapıldığını, neden yapıldığını anlatan kısa bir açıklama var.

| # | Konu | Öne çıkan |
|---|---|---|
| [1](01-er-diagram) | Varlık-ilişki diyagramı | Fizik tedavi merkezi: zayıf varlık, N:M, öz yinelemeli ilişki |
| [2](02-ddl-constraints) | Tablolar ve kısıtlar | Bileşik anahtarlar, karşılıklı yabancı anahtarlar |
| [3](03-basic-queries) | Temel sorgular | `SELECT`, `WHERE`, `INSERT`, `UPDATE`, `DELETE` |
| [4](04-filtering-aggregation) | Filtreleme ve özetleme | `LIKE`, `BETWEEN`, `TOP`, `COUNT`, `AVG` |
| [5](05-joins) | JOIN türleri | `INNER`, `LEFT`, `RIGHT`, `SELF JOIN` |
| [6](06-grouping-subqueries) | Gruplama ve alt sorgular | `HAVING`, `CASE`, `NOT EXISTS`, `UNION` |
| [7](07-stored-procedures) | Saklı yordamlar | `OUTPUT`, `THROW`, `TRY/CATCH`, transaction |
| [8](08-triggers) | Tetikleyiciler | `AFTER`, `INSTEAD OF`, `inserted` / `deleted` |

## Çalıştırma

1. 1 ve 2. lablar kendi veri tabanını oluşturur, doğrudan çalışır.
2. 3–8. lablar BikeStores örnek veri tabanını kullanır. Kurulum dosyaları: [sqlservertutorial.net](https://www.sqlservertutorial.net/sql-server-sample-database/).
3. 3, 4, 7 ve 8. lablar veriyi değiştirir. Her birinden önce BikeStores'u sıfırdan kurun ve dosyayı baştan sona çalıştırın.

Dosyalar ders teslimlerinin gözden geçirilmiş halidir. 2, 3, 4 ve 7. lablardaki bazı hatalar yüklemeden önce düzeltildi.
