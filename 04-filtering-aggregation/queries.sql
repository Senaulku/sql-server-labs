USE BikeStores;
GO

--1
SELECT first_name, last_name, email
FROM sales.customers
WHERE last_name LIKE 'M____'
  AND email LIKE '%@yahoo.com';

--2
SELECT product_name AS [Urun Adi], list_price AS [Liste Fiyati]
FROM production.products
WHERE brand_id IN (3,4,8)
  AND list_price BETWEEN 1000 AND 2000;

--3
SELECT first_name, last_name, phone, email
FROM sales.customers
WHERE state NOT IN ('CA', 'TX')
  AND phone IS NOT NULL
  AND email NOT LIKE '%@aol.com';

--4
SELECT first_name, last_name, city, zip_code
FROM sales.customers
WHERE state = 'CA'
  AND last_name LIKE '[M-P]%'
  AND zip_code LIKE '9[12]%';

--5
SELECT TOP (5) product_name, list_price
FROM production.products
WHERE category_id = 5
  AND model_year = 2018
ORDER BY list_price DESC;

--6
SELECT COUNT(*) AS Musteri_Sayisi, COUNT(phone) AS Telefonu_Olan, COUNT(DISTINCT city) AS Sehir_Sayisi
FROM sales.customers
WHERE state = 'NY';

--7
SELECT COUNT(*) AS Siparis_Sayisi, MIN(order_date) AS Ilk_Siparis, MAX(order_date) AS Son_Siparis
FROM sales.orders
WHERE store_id = 2
  AND order_date BETWEEN '2017-04-01' AND '2017-06-30';

--8
SELECT p.product_name, c.category_name, p.model_year, p.list_price
FROM production.products AS p, production.categories AS c
WHERE p.category_id = c.category_id
  AND c.category_name IN ('Children Bicycles', 'Comfort Bicycles')
  AND p.list_price BETWEEN 400 AND 600;

--9
SELECT COUNT(DISTINCT o.order_id) AS Siparis_Sayisi, SUM(i.quantity * i.list_price * (1 - i.discount)) AS Net_Tutar
FROM sales.orders AS o, sales.order_items AS i
WHERE o.order_id = i.order_id
  AND o.store_id = 2
  AND o.order_date BETWEEN '2017-02-01' AND '2017-02-28';

--10
SELECT COUNT(DISTINCT o.customer_id) AS Musteri_Sayisi
FROM sales.orders AS o, sales.order_items AS i, production.products AS p
WHERE o.order_id = i.order_id
  AND i.product_id = p.product_id
  AND o.store_id = 3
  AND p.product_name LIKE '%Townie%';

--11
SELECT TOP (3) o.order_id, c.first_name, c.last_name,
       i.quantity * i.list_price * (1 - i.discount) AS Net_Tutar
FROM sales.orders AS o, sales.order_items AS i, sales.customers AS c
WHERE o.order_id = i.order_id
  AND o.customer_id = c.customer_id
  AND c.state = 'TX'
  AND o.order_date BETWEEN '2017-01-01' AND '2017-12-31'
ORDER BY Net_Tutar DESC;

--12
SELECT AVG(list_price) AS Ortalama_Fiyat
FROM production.products
WHERE category_id = 7
  AND model_year = 2018;

SELECT product_name, list_price
FROM production.products
WHERE category_id = 7
  AND model_year = 2018
  AND list_price > 3211.800476;


--13
SELECT product_id, product_name, list_price FROM production.products WHERE
product_name IN ('Heller Shagamaw GX1 - 2018', 'Trek CrossRip 2 - 2018');

INSERT INTO sales.orders (customer_id, order_status, order_date,
required_date, shipped_date, store_id, staff_id) VALUES (560, 1, '2026-11-10',
'2026-11-17', NULL, 3, 10);

SELECT MAX(order_id) AS Yeni_Siparis FROM sales.orders WHERE customer_id =
560; 

--13.4
INSERT INTO sales.order_items (order_id, item_id, product_id, quantity, list_price, discount)
VALUES (1616, 1, 137, 1, 2599.00, 0.07),
       (1616, 2, 170, 2, 1299.99, 0);

SELECT COUNT(*) AS Kalem_Sayisi, SUM(quantity * list_price * (1 -discount)) AS Net_Tutar FROM sales.order_items WHERE order_id = 1616;

--14
SELECT product_id, product_name, list_price FROM production.products
WHERE brand_id IN (2, 6) AND product_name LIKE '%20%';

--14.2
UPDATE production.products
SET list_price = list_price * 0.90
WHERE brand_id IN (2, 6)
  AND product_name LIKE '%20%'
  AND list_price BETWEEN 200 AND 400;

SELECT product_id, product_name, list_price FROM production.products WHERE brand_id IN (2, 6) AND product_name LIKE '%20%';

--15
SELECT product_id FROM production.products WHERE product_name LIKE
'%Remedy%';

SELECT COUNT(*) AS Stok_Kaydi FROM production.stocks WHERE store_id = 2;

--15.3
DELETE FROM production.stocks
WHERE store_id = 2
  AND quantity BETWEEN 0 AND 10
  AND product_id IN (8,47,134,139,140);

SELECT COUNT(*) AS Stok_Kaydi FROM production.stocks WHERE store_id = 2;
