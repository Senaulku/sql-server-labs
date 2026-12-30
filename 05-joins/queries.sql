USE BikeStores;
GO

-- 1
SELECT o.order_id, o.order_date, o.order_status,c.first_name, c.last_name
FROM sales.orders AS o
INNER JOIN sales.customers AS c
        ON o.customer_id = c.customer_id
WHERE c.state = 'NY'
  AND o.store_id = 2
  AND o.order_date BETWEEN '2016-01-01' AND '2017-12-31'
  AND o.shipped_date IS NULL
ORDER BY o.order_date ASC;

-- 2
SELECT p.product_name, b.brand_name, c.category_name, p.list_price
FROM production.products AS p
INNER JOIN production.brands AS b
        ON p.brand_id = b.brand_id
INNER JOIN production.categories AS c
        ON p.category_id = c.category_id
WHERE b.brand_name IN ('Sun Bicycles', 'Surly')
  AND c.category_name LIKE '%Bicycles'
  AND p.list_price BETWEEN 500 AND 2000
ORDER BY b.brand_name ASC,p.list_price DESC;

-- 3
SELECT o.order_id, o.order_date, p.product_name, oi.quantity,oi.list_price 
FROM sales.orders AS o
INNER JOIN sales.order_items AS oi
        ON o.order_id = oi.order_id
INNER JOIN production.products AS p
        ON oi.product_id = p.product_id
INNER JOIN production.brands AS b
        ON p.brand_id = b.brand_id
WHERE o.store_id = 2
  AND o.order_date BETWEEN '2018-04-01' AND '2018-06-30'
  AND b.brand_name = 'Surly'
ORDER BY o.order_date, o.order_id;

-- 4
SELECT COUNT(DISTINCT o.order_id) AS Siparis_Sayisi,
       SUM(oi.quantity) AS Toplam_Adet,
       SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS Net_Tutar
FROM sales.orders AS o
INNER JOIN sales.order_items AS oi
        ON o.order_id = oi.order_id
INNER JOIN production.products AS p
        ON oi.product_id = p.product_id
INNER JOIN sales.customers AS c
        ON o.customer_id = c.customer_id
WHERE c.state = 'TX'
  AND o.order_date BETWEEN '2018-01-01' AND '2018-12-31'
  AND p.category_id = 3;

-- 5
SELECT p.product_name, p.model_year, p.list_price, c.category_name
FROM production.products AS p
INNER JOIN production.categories AS c
        ON p.category_id = c.category_id
LEFT JOIN sales.order_items AS oi
        ON p.product_id = oi.product_id
WHERE c.category_name = 'Children Bicycles'
  AND oi.product_id IS NULL;

-- 6
SELECT b.brand_id, b.brand_name
FROM production.brands AS b
LEFT JOIN production.products AS p
       ON b.brand_id = p.brand_id
      AND p.model_year = 2017
WHERE p.product_id IS NULL;

-- 7
SELECT o.order_id, o.customer_id, s.store_name
FROM sales.orders AS o
RIGHT JOIN sales.stores AS s
        ON o.store_id = s.store_id
       AND o.order_date = '2017-02-26'
ORDER BY s.store_name;

-- 8
SELECT c.first_name, c.last_name,
       o1.order_id AS Siparis1_ID, o1.order_date AS Siparis1_Tarih,
       o2.order_id AS Siparis2_ID, o2.order_date AS Siparis2_Tarih
FROM sales.orders AS o1
INNER JOIN sales.orders AS o2
        ON o1.customer_id = o2.customer_id
INNER JOIN sales.customers AS c
        ON o1.customer_id = c.customer_id
WHERE o1.store_id = 2
  AND o2.store_id = 2
  AND o1.order_date BETWEEN '2016-01-01' AND '2016-12-31'
  AND o2.order_date BETWEEN '2017-01-01' AND '2017-12-31';

-- 9
SELECT TOP 5
       o.order_id, c.first_name, c.last_name, p.product_name, b.brand_name,oi.quantity * oi.list_price * (1 - oi.discount) AS Net_Tutar
FROM sales.order_items AS oi
INNER JOIN sales.orders AS o
        ON oi.order_id = o.order_id
INNER JOIN sales.customers AS c
        ON o.customer_id = c.customer_id
INNER JOIN production.products AS p
        ON oi.product_id = p.product_id
INNER JOIN production.brands AS b
        ON p.brand_id = b.brand_id
WHERE o.store_id = 2
  AND o.order_date BETWEEN '2017-01-01' AND '2017-12-31'
ORDER BY Net_Tutar DESC;

-- 10
SELECT o1.order_id, o1.order_date, c.first_name, c.last_name
FROM sales.orders AS o1
INNER JOIN sales.customers AS c
        ON o1.customer_id = c.customer_id
LEFT JOIN sales.orders AS o2
       ON o1.customer_id = o2.customer_id
      AND o2.order_date BETWEEN '2018-01-01' AND '2018-12-31'
WHERE o1.store_id = 2
  AND o1.order_date BETWEEN '2016-03-01' AND '2016-03-10'
  AND o2.order_id IS NULL
ORDER BY o1.order_date ASC;
