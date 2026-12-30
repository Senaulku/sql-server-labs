USE BikeStores;
GO

--1
CREATE PROCEDURE usp_MarkaUrunleri
    @marka_adi  VARCHAR(255)
AS
BEGIN
    SELECT p.product_name, c.category_name, p.list_price
    FROM production.products AS p
    INNER JOIN production.brands AS b ON p.brand_id = b.brand_id
    INNER JOIN production.categories AS c ON p.category_id = c.category_id
    WHERE b.brand_name = @marka_adi
      AND p.model_year = 2017
    ORDER BY p.list_price DESC;
END
GO

EXEC usp_MarkaUrunleri 'Haro';
GO

--2
CREATE PROCEDURE usp_PersonelDurumOzeti
    @personel_id INT,
    @yil INT = 2017
AS
BEGIN
    SELECT order_status, COUNT(*) AS Siparis_Sayisi
    FROM sales.orders
    WHERE staff_id = @personel_id
      AND YEAR(order_date) = @yil
    GROUP BY order_status
    ORDER BY order_status;
END
GO

EXEC usp_PersonelDurumOzeti 6;
EXEC usp_PersonelDurumOzeti 6, 2018;
GO

--3
CREATE PROCEDURE usp_PersonelSatisOzeti 
    @personel_id INT,
    @siparis_sayisi INT OUTPUT,
    @net_ciro DECIMAL(12, 2) OUTPUT
AS
BEGIN
    SELECT @siparis_sayisi = COUNT(DISTINCT o.order_id),
           @net_ciro = SUM(oi.quantity * oi.list_price * (1 - oi.discount))
    FROM sales.orders AS o
    INNER JOIN sales.order_items AS oi ON o.order_id = oi.order_id
    WHERE o.staff_id = @personel_id;

    IF @siparis_sayisi IS NULL
        SET @siparis_sayisi = 0;
    IF @net_ciro IS NULL
        SET @net_ciro = 0;
END
GO

DECLARE @s1 INT, @n1 DECIMAL(12, 2), @s2 INT, @n2 DECIMAL(12, 2);
EXEC usp_PersonelSatisOzeti 3, @s1 OUTPUT, @n1 OUTPUT;
EXEC usp_PersonelSatisOzeti 1, @s2 OUTPUT, @n2 OUTPUT; 
SELECT @s1 AS Siparis_3, @n1 AS Net_3, @s2 AS Siparis_1, @n2 AS Net_1;
GO

--4
CREATE PROCEDURE usp_StokGuncelle
     @magaza_id INT, 
     @urun_id INT, 
     @miktar INT
AS
BEGIN
    IF NOT EXISTS ( SELECT 1 FROM production.stocks WHERE store_id = @magaza_id AND product_id = @urun_id)
        RETURN 1;

    IF @miktar < 0
        RETURN 2;

    UPDATE production.stocks
    SET quantity = @miktar
    WHERE store_id = @magaza_id AND product_id = @urun_id;

    RETURN 0;
END
GO

DECLARE @r1 INT, @r2 INT, @r3 INT; 
EXEC @r1 = usp_StokGuncelle 2, 1, 50; EXEC @r2 = usp_StokGuncelle 2, 9999, 5; 
EXEC @r3 = usp_StokGuncelle 2, 2, -3; 
SELECT @r1 AS Kod1, @r2 AS Kod2, @r3 AS Kod3;
SELECT product_id, quantity FROM production.stocks WHERE store_id = 2 AND product_id IN (1,2);
GO

--5
CREATE PROCEDURE usp_PersonelEkle
    @ad VARCHAR(50), 
    @soyad VARCHAR(50), 
    @email VARCHAR(255),
    @magaza_id INT, 
    @yonetici_id INT, 
    @yeni_id INT OUTPUT
AS
BEGIN
    IF EXISTS (SELECT 1 FROM sales.staffs WHERE email = @email)
    BEGIN
        THROW 50001 , 'Aynı e-posta adresiyle kayıtlı bir personel var',1;
    END

    INSERT INTO sales.staffs (first_name, last_name, email, active, store_id, manager_id)
    VALUES (@ad, @soyad, @email, 1, @magaza_id, @yonetici_id);

    SET @yeni_id = SCOPE_IDENTITY();
END
GO

DECLARE @id INT; 
EXEC usp_PersonelEkle 'Mehmet', 'Demir', 'mehmet.demir@bikes.shop', 2, 5, @id OUTPUT; 
SELECT @id AS Yeni_Id;
GO

BEGIN TRY 
    DECLARE @id INT; 
    EXEC usp_PersonelEkle 'Fabiola', 'Jackson','fabiola.jackson@bikes.shop', 1, NULL, @id OUTPUT; 
END TRY 
BEGIN CATCH 
    SELECT ERROR_NUMBER() AS Hata_No; 
END CATCH;
GO

--6
CREATE PROCEDURE usp_MarkaFiyatIndir
    @marka_id INT, 
    @model_yili SMALLINT, 
    @oran DECIMAL(4, 2),
    @etkilenen INT OUTPUT
AS
BEGIN
    IF @oran <= 0 OR @oran > 0.50
    BEGIN
        THROW 50002 , 'HATA' , 1;
    END
    
    UPDATE production.products
    SET list_price = list_price * (1 - @oran)
    WHERE brand_id = @marka_id
      AND model_year = @model_yili;

    SET @etkilenen = @@ROWCOUNT;
END
GO

DECLARE @e INT; 
EXEC usp_MarkaFiyatIndir 8, 2018, 0.15, @e OUTPUT; 
SELECT @e AS Etkilenen;
GO

BEGIN TRY 
    DECLARE @e INT; 
    EXEC usp_MarkaFiyatIndir 8, 2018, 0, @e OUTPUT; 
END TRY 
BEGIN CATCH 
    SELECT ERROR_NUMBER() AS Hata_No; 
END CATCH;
GO

--7
CREATE PROCEDURE usp_KategoriSatisRaporu
    @magaza_id INT = NULL, 
    @yil INT = NULL
AS
BEGIN
    SELECT c.category_name,
           COUNT(DISTINCT o.order_id) AS Siparis_Sayisi,
           SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS Net_Ciro
    FROM sales.orders AS o
    INNER JOIN sales.order_items AS oi ON o.order_id = oi.order_id
    INNER JOIN production.products AS p ON oi.product_id = p.product_id
    INNER JOIN production.categories AS c ON p.category_id = c.category_id
    WHERE (@magaza_id IS NULL OR o.store_id = @magaza_id)
      AND (@yil IS NULL OR YEAR(o.order_date) = @yil)
    GROUP BY c.category_name
    ORDER BY Net_Ciro DESC;
END
GO

EXEC usp_KategoriSatisRaporu;
EXEC usp_KategoriSatisRaporu @magaza_id = 3;
EXEC usp_KategoriSatisRaporu @yil = 2018;
GO

--8
CREATE PROCEDURE usp_UrunSegmentleri
    @kategori_id INT, 
    @min_adet INT = 5
AS
BEGIN
    SELECT p.product_name,
           SUM(oi.quantity) AS Toplam_Adet,
           SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS Net_Ciro,
           CASE
               WHEN SUM(oi.quantity) >= 100 THEN 'Cok Satan'
               WHEN SUM(oi.quantity) >= 20 THEN 'Orta'
               ELSE 'Az Satan'
           END AS Segment
    FROM production.products AS p
    INNER JOIN sales.order_items AS oi ON p.product_id = oi.product_id
    WHERE p.category_id = @kategori_id
    GROUP BY p.product_id, p.product_name
    HAVING SUM(oi.quantity) >= @min_adet
    ORDER BY Toplam_Adet DESC;

    RETURN @@ROWCOUNT;
END
GO

DECLARE @n INT;
EXEC @n = usp_UrunSegmentleri 4;
SELECT @n AS Satir_Sayisi;
GO

--9
CREATE PROCEDURE usp_KalemSil
    @siparis_id INT, 
    @kalem_id INT, 
    @iade_adet INT OUTPUT
AS 
BEGIN
    DECLARE @magaza_id INT, @durum INT, @urun_id INT, @adet INT;

    SELECT @urun_id = i.product_id, @adet = i.quantity,
           @magaza_id = o.store_id, @durum = o.order_status
    FROM sales.order_items AS i
    INNER JOIN sales.orders AS o ON i.order_id = o.order_id
    WHERE i.order_id = @siparis_id AND i.item_id = @kalem_id;

    IF @urun_id IS NULL
    BEGIN
        THROW 50003, 'Sipariş kalemi yok', 1;
    END

    IF @durum = 4
    BEGIN
        THROW 50004, 'Sipariş tamamlanmış', 1;
    END

    BEGIN TRY
        BEGIN TRAN;

        UPDATE production.stocks
        SET quantity = quantity + @adet
        WHERE store_id = @magaza_id AND product_id = @urun_id;

        SET @iade_adet = @adet;

        DELETE FROM sales.order_items
        WHERE order_id = @siparis_id AND item_id = @kalem_id;

        COMMIT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK;
        THROW;
    END CATCH
END
GO

SELECT i.item_id, i.product_id, i.quantity, s.quantity AS Stok FROM sales.order_items AS i
INNER JOIN production.stocks AS s ON s.product_id = i.product_id AND s.store_id = 1 WHERE i.order_id = 1490;

DECLARE @a INT; 
EXEC usp_KalemSil 1490, 1, @a OUTPUT; 
SELECT @a AS Iade_Adet;

SELECT i.item_id, i.product_id, i.quantity, s.quantity AS Stok FROM sales.order_items AS i
INNER JOIN production.stocks AS s ON s.product_id = i.product_id AND s.store_id = 1 WHERE i.order_id = 1490;
GO

BEGIN TRY 
    DECLARE @a INT; 
    EXEC usp_KalemSil 1474, 1, @a OUTPUT; 
END TRY 
BEGIN CATCH 
    SELECT ERROR_NUMBER() AS Hata_No; 
END CATCH;
GO

--10
CREATE PROCEDURE usp_KalemEkle
    @siparis_id INT, 
    @urun_id INT, 
    @adet INT, 
    @indirim DECIMAL(4, 2),
    @yeni_kalem INT OUTPUT
AS
BEGIN
    DECLARE @magaza_id INT, @durum INT, @stok INT, @fiyat DECIMAL(10, 2);

    SELECT @magaza_id = store_id, @durum = order_status
    FROM sales.orders
    WHERE order_id = @siparis_id;

    IF @magaza_id IS NULL OR @durum = 4
    BEGIN
        THROW 50006, 'Sipariş yok ya da tamamlanmış.', 1;
    END

    SELECT @stok = quantity
    FROM production.stocks
    WHERE store_id = @magaza_id AND product_id = @urun_id;

    IF @stok IS NULL OR @stok < @adet
    BEGIN
        THROW 50005, 'Siparişin mağazasında ürünün stoğu yok.', 1;
    END

    SELECT @fiyat = list_price FROM production.products WHERE product_id = @urun_id;

    BEGIN TRY
        BEGIN TRAN;

        SELECT @yeni_kalem = MAX(item_id) + 1
        FROM sales.order_items
        WHERE order_id = @siparis_id;

        IF @yeni_kalem IS NULL
            SET @yeni_kalem = 1;

        INSERT INTO sales.order_items (order_id, item_id, product_id, quantity, list_price, discount)
        VALUES (@siparis_id, @yeni_kalem, @urun_id, @adet, @fiyat, @indirim);

        UPDATE production.stocks
        SET quantity = quantity - @adet
        WHERE store_id = @magaza_id AND product_id = @urun_id;

        COMMIT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK;
        THROW;
    END CATCH
END
GO

DECLARE @k INT; 
EXEC usp_KalemEkle 1481, 10, 2, 0.10, @k OUTPUT; 
SELECT @k AS Yeni_Kalem;

SELECT i.item_id, i.product_id, i.quantity, i.discount, s.quantity AS Kalan_Stok FROM sales.order_items AS i 
INNER JOIN production.stocks AS s ON s.product_id = i.product_id AND s.store_id = 2
WHERE i.order_id = 1481;
GO

BEGIN TRY 
    DECLARE @k INT; 
    EXEC usp_KalemEkle 1481, 10, 1000, 0, @k OUTPUT; 
END TRY 
BEGIN CATCH 
    SELECT ERROR_NUMBER() AS Hata_No, (SELECT COUNT(*) FROM sales.order_items WHERE order_id = 1481) AS Kalem_Sayisi; 
END CATCH;
GO
