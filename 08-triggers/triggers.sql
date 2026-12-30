USE BikeStores;
GO

--1
CREATE TABLE production.urun_log (log_id INT IDENTITY(1, 1) PRIMARY KEY, product_id INT, product_name VARCHAR(255), islem VARCHAR(10), islem_tarihi DATETIME);
GO

CREATE TRIGGER trg_UrunEkleme
ON production.products
AFTER INSERT
AS
BEGIN
    INSERT INTO production.urun_log (product_id, product_name, islem, islem_tarihi)
    SELECT product_id, product_name, 'EKLEME', GETDATE()
    FROM inserted;
END
GO

INSERT INTO production.products (product_name, brand_id, category_id, model_year, list_price) VALUES ('Deneme Bisiklet 1', 2, 1, 2026, 300), ('Deneme Bisiklet 2', 2, 1, 2026, 350);

SELECT product_id, product_name, islem FROM production.urun_log ORDER BY log_id;
GO

--2
CREATE TRIGGER trg_UrunSilme
ON production.products
AFTER DELETE
AS
BEGIN
    INSERT INTO production.urun_log (product_id, product_name, islem, islem_tarihi)
    SELECT product_id, product_name, 'SILME', GETDATE()
    FROM deleted;
END
GO

DELETE FROM production.products WHERE product_name LIKE 'Deneme Bisiklet%';

SELECT product_id, product_name, islem FROM production.urun_log ORDER BY log_id;
GO

--3
CREATE TABLE production.stok_log (log_id INT IDENTITY(1, 1) PRIMARY KEY, store_id INT, product_id INT, eski_miktar INT, yeni_miktar INT, degisim_tarihi DATETIME);
GO

CREATE TRIGGER trg_StokDegisimi
ON production.stocks
AFTER UPDATE
AS
BEGIN
    IF UPDATE(quantity)
    BEGIN
        INSERT INTO production.stok_log (store_id, product_id, eski_miktar, yeni_miktar, degisim_tarihi)
        SELECT i.store_id, i.product_id, d.quantity, i.quantity, GETDATE()
        FROM inserted AS i
        INNER JOIN deleted AS d ON i.store_id = d.store_id AND i.product_id = d.product_id
        WHERE i.quantity <> d.quantity;
    END
END
GO

UPDATE production.stocks SET quantity = quantity + 5 WHERE store_id = 1 AND product_id IN (1, 2, 3);
UPDATE production.stocks SET quantity = quantity WHERE store_id = 1 AND product_id = 4;

SELECT store_id, product_id, eski_miktar, yeni_miktar FROM production.stok_log ORDER BY log_id;
GO

--4
CREATE TRIGGER trg_StokKontrol
ON production.stocks
AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS (SELECT 1 FROM inserted WHERE quantity < 0)
    BEGIN
        THROW 50010, 'Stok miktarı negatif olamaz', 1;
    END
END
GO

UPDATE production.stocks SET quantity = 40 WHERE store_id = 1 AND product_id = 5;
BEGIN TRY
    UPDATE production.stocks SET quantity = -1 WHERE store_id = 1 AND product_id IN (1, 2, 3);
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS Hata_No;
END CATCH;

SELECT product_id, quantity, (SELECT COUNT(*) FROM production.stok_log) AS Log_Sayisi FROM production.stocks WHERE store_id = 1 AND product_id IN (1, 2, 3, 5) ORDER BY product_id;
GO

--5
INSERT INTO sales.stores (store_name, city, state) VALUES ('Deneme Magaza', 'Eskisehir', 'ES');
GO

CREATE TRIGGER trg_MagazaSilme
ON sales.stores
INSTEAD OF DELETE
AS
BEGIN
    IF EXISTS (SELECT 1 FROM sales.orders WHERE store_id IN (SELECT store_id FROM deleted))
    BEGIN
        THROW 50012, 'Siparişi olan mağaza silinemez', 1;
    END

    DELETE FROM sales.stores
    WHERE store_id IN (SELECT store_id FROM deleted);
END
GO

DELETE FROM sales.stores WHERE store_name = 'Deneme Magaza';
BEGIN TRY
    DELETE FROM sales.stores WHERE store_id = 3;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS Hata_No;
END CATCH;

SELECT COUNT(*) AS Magaza_Sayisi, (SELECT COUNT(*) FROM sales.orders WHERE store_id = 3) AS Magaza3_Siparis FROM sales.stores;
GO

--6
SELECT s.product_id, s.quantity FROM production.stocks AS s INNER JOIN sales.order_items AS i ON s.product_id = i.product_id WHERE i.order_id = 1484 AND s.store_id = 2 ORDER BY s.product_id;
GO

CREATE TRIGGER trg_KalemSilStokIade
ON sales.order_items
AFTER DELETE
AS
BEGIN
    UPDATE s
    SET s.quantity = s.quantity + t.adet
    FROM production.stocks AS s
    INNER JOIN (SELECT o.store_id, d.product_id, SUM(d.quantity) AS adet
                FROM deleted AS d
                INNER JOIN sales.orders AS o ON d.order_id = o.order_id
                GROUP BY o.store_id, d.product_id) AS t
        ON s.store_id = t.store_id AND s.product_id = t.product_id;
END
GO

DELETE FROM sales.order_items WHERE order_id = 1484;

SELECT product_id, quantity FROM production.stocks WHERE store_id = 2 AND product_id IN (49, 295, 304) ORDER BY product_id;
GO

--7
SELECT s.product_id, s.quantity FROM production.stocks AS s INNER JOIN sales.order_items AS i ON s.product_id = i.product_id WHERE i.order_id = 1611 AND s.store_id = 2 ORDER BY s.product_id;
GO

CREATE TRIGGER trg_SiparisYenidenAc
ON sales.orders
AFTER UPDATE
AS
BEGIN
    UPDATE s
    SET s.quantity = s.quantity - t.adet
    FROM production.stocks AS s
    INNER JOIN (SELECT i.store_id, oi.product_id, SUM(oi.quantity) AS adet
                FROM inserted AS i
                INNER JOIN deleted AS d ON i.order_id = d.order_id
                INNER JOIN sales.order_items AS oi ON i.order_id = oi.order_id
                WHERE d.order_status = 3 AND i.order_status = 1
                GROUP BY i.store_id, oi.product_id) AS t
        ON s.store_id = t.store_id AND s.product_id = t.product_id;
END
GO

UPDATE sales.orders SET order_status = 1 WHERE order_id = 1611;
UPDATE sales.orders SET order_status = 1 WHERE order_id = 1611;

SELECT s.product_id, s.quantity FROM production.stocks AS s INNER JOIN sales.order_items AS i ON s.product_id = i.product_id WHERE i.order_id = 1611 AND s.store_id = 2 ORDER BY s.product_id;
GO

--8
CREATE TRIGGER trg_SiparisPersonelAktif
ON sales.orders
AFTER INSERT
AS
BEGIN
    IF EXISTS (SELECT 1
               FROM inserted AS i
               INNER JOIN sales.staffs AS s ON i.staff_id = s.staff_id
               WHERE s.active = 0)
    BEGIN
        THROW 50011, 'Personel aktif değil', 1;
    END
END
GO

UPDATE sales.staffs SET active = 0 WHERE staff_id = 5;
INSERT INTO sales.orders (customer_id, order_status, order_date, required_date, store_id, staff_id) VALUES (2, 1, '2026-12-15', '2026-12-22', 2, 6);
BEGIN TRY
    INSERT INTO sales.orders (customer_id, order_status, order_date, required_date, store_id, staff_id) VALUES (3, 1, '2026-12-15', '2026-12-22', 2, 5);
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS Hata_No, (SELECT COUNT(*) FROM sales.orders) AS Siparis_Sayisi;
END CATCH;
GO

--9
CREATE TABLE production.urun_satis_ozet (product_id INT PRIMARY KEY, toplam_adet INT);
INSERT INTO production.urun_satis_ozet SELECT product_id, SUM(quantity) FROM sales.order_items GROUP BY product_id;
GO

CREATE TRIGGER trg_UrunSatisOzet
ON sales.order_items
AFTER INSERT, DELETE
AS
BEGIN
    INSERT INTO production.urun_satis_ozet (product_id, toplam_adet)
    SELECT DISTINCT product_id, 0
    FROM inserted
    WHERE product_id NOT IN (SELECT product_id FROM production.urun_satis_ozet);

    UPDATE z
    SET z.toplam_adet = z.toplam_adet + t.adet
    FROM production.urun_satis_ozet AS z
    INNER JOIN (SELECT product_id, SUM(quantity) AS adet
                FROM inserted
                GROUP BY product_id) AS t ON z.product_id = t.product_id;

    UPDATE z
    SET z.toplam_adet = z.toplam_adet - t.adet
    FROM production.urun_satis_ozet AS z
    INNER JOIN (SELECT product_id, SUM(quantity) AS adet
                FROM deleted
                GROUP BY product_id) AS t ON z.product_id = t.product_id;
END
GO

INSERT INTO sales.order_items (order_id, item_id, product_id, quantity, list_price, discount) VALUES (1485, 3, 10, 1, 1549.00, 0), (1485, 4, 11, 2, 1680.99, 0);
DELETE FROM sales.order_items WHERE order_id = 1485 AND item_id = 4;

SELECT z.product_id, z.toplam_adet, (SELECT ISNULL(SUM(quantity), 0) FROM sales.order_items AS i WHERE i.product_id = z.product_id) AS Gercek FROM production.urun_satis_ozet AS z WHERE z.product_id IN (10, 11) ORDER BY z.product_id;
GO

--10
CREATE TABLE production.stok_uyari (store_id INT, product_id INT, PRIMARY KEY (store_id, product_id));
GO

CREATE TRIGGER trg_StokUyari
ON production.stocks
AFTER UPDATE
AS
BEGIN
    IF UPDATE(quantity)
    BEGIN
        INSERT INTO production.stok_uyari (store_id, product_id)
        SELECT i.store_id, i.product_id
        FROM inserted AS i
        WHERE i.quantity < 3
          AND NOT EXISTS (SELECT 1
                          FROM production.stok_uyari AS u
                          WHERE u.store_id = i.store_id AND u.product_id = i.product_id);

        DELETE u
        FROM production.stok_uyari AS u
        INNER JOIN inserted AS i ON u.store_id = i.store_id AND u.product_id = i.product_id
        WHERE i.quantity >= 3;
    END
END
GO

UPDATE production.stocks SET quantity = 2 WHERE store_id = 3 AND product_id IN (1, 2, 3);
UPDATE production.stocks SET quantity = 1 WHERE store_id = 3 AND product_id = 1;
UPDATE production.stocks SET quantity = 8 WHERE store_id = 3 AND product_id = 2;

SELECT store_id, product_id FROM production.stok_uyari ORDER BY store_id, product_id;
GO
