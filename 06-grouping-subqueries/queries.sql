USE BikeStores;
GO

--1
SELECT brand_id,
       COUNT(*)        AS Urun_Sayisi,
       AVG(list_price) AS Ortalama_Fiyat,
       MIN(list_price) AS En_Dusuk,
       MAX(list_price) AS En_Yuksek
FROM production.products
WHERE model_year = 2017
GROUP BY brand_id
ORDER BY Urun_Sayisi DESC;

--2
SELECT c.category_name,
       SUM(s.quantity)     AS Toplam_Stok,
       COUNT(s.product_id) AS Urun_Sayisi
FROM production.stocks AS s
INNER JOIN production.products AS p ON s.product_id = p.product_id
INNER JOIN production.categories AS c ON p.category_id = c.category_id
WHERE s.store_id = 2
GROUP BY c.category_name
ORDER BY Toplam_Stok DESC;

--3
SELECT city,
       COUNT(*)     AS Musteri_Sayisi,
       COUNT(phone) AS Telefonu_Olan
FROM sales.customers
WHERE state = 'TX'
GROUP BY city
HAVING COUNT(*) > 7
ORDER BY Musteri_Sayisi DESC;


--4
SELECT st.store_name,
       c.category_name,
       SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS Net_Ciro
FROM sales.orders AS o
INNER JOIN sales.order_items AS oi ON o.order_id = oi.order_id
INNER JOIN production.products AS p ON oi.product_id = p.product_id
INNER JOIN production.categories AS c ON p.category_id = c.category_id
INNER JOIN sales.stores AS st ON o.store_id = st.store_id
WHERE o.order_date BETWEEN '2017-01-01' AND '2017-12-31'
GROUP BY st.store_name,c.category_name
HAVING SUM(oi.quantity * oi.list_price * (1 - oi.discount)) > 200000
ORDER BY Net_Ciro DESC;

--5
SELECT sf.staff_id,
       sf.first_name,
       sf.last_name,
       COUNT(DISTINCT o.order_id) AS Siparis_Sayisi,
       ISNULL(SUM(oi.quantity * oi.list_price * (1 - oi.discount)), 0) AS Net_Ciro
FROM sales.staffs AS sf
LEFT JOIN sales.orders AS o
       ON sf.staff_id = o.staff_id
      AND o.order_date BETWEEN '2017-01-01' AND '2017-12-31'
LEFT JOIN sales.order_items AS oi ON o.order_id = oi.order_id
GROUP BY sf.staff_id, sf.first_name, sf.last_name
ORDER BY sf.staff_id;

--6
SELECT CASE 
           WHEN p.list_price < 1000 THEN 'Ekonomik'
           WHEN p.list_price < 3000 THEN 'Orta'
           ELSE 'Ust'
       END AS Segment,
       COUNT(*) AS Urun_sayisi,
       AVG(p.list_price) AS Ortalama_Fiyat
FROM production.products AS p
INNER JOIN production.brands AS b ON p.brand_id = b.brand_id
WHERE b.brand_name = 'Trek'
GROUP BY CASE
             WHEN p.list_price < 1000 THEN 'Ekonomik'
             WHEN p.list_price < 3000 THEN 'Orta'
             ELSE 'Ust'
        END;

--7
SELECT p.product_name, p.model_year, p.list_price
FROM production.products AS p
WHERE p.category_id = 6
 AND NOT EXISTS(
                SELECT 1
                FROM sales.order_items AS oi
                INNER JOIN sales.orders AS o ON oi.order_id = o.order_id
                WHERE oi.product_id = p.product_id
                 AND o.store_id = 2
  );

--8
SELECT first_name, last_name, email, 'Musteri' AS Tur
FROM sales.customers
WHERE city = 'Baldwin'
UNION
SELECT first_name, last_name, email, 'Personel'
FROM sales.staffs
WHERE store_id = 2
ORDER BY last_name;

--9
SELECT c.category_name,
       COUNT(*)          AS Urun_Sayisi,
       AVG(p.list_price) AS Ortalama_Fiyat
FROM production.products AS p
INNER JOIN production.categories AS c ON p.category_id = c.category_id
WHERE p.model_year = 2017
GROUP BY c.category_name
HAVING AVG(p.list_price) > (SELECT AVG(list_price) FROM production.products WHERE model_year = 2017);

--10
CREATE TABLE sales.kategori_satis_ozeti (kategori_adi VARCHAR(255), toplam_adet INT, net_ciro DECIMAL(12, 2));
INSERT INTO sales.kategori_satis_ozeti (kategori_adi,toplam_adet,net_ciro)
SELECT c.category_name,
       SUM(oi.quantity),
       SUM(oi.quantity * oi.list_price * (1 - oi.discount))
FROM sales.orders AS o
INNER JOIN sales.order_items AS oi ON o.order_id = oi.order_id
INNER JOIN production.products AS p ON oi.product_id = p.product_id
INNER JOIN production.categories AS c ON p.category_id = c.category_id
WHERE o.store_id = 2
    AND o.order_date BETWEEN '2016-01-01' AND '2016-12-31'
GROUP BY c.category_name;
SELECT * FROM sales.kategori_satis_ozeti ORDER BY net_ciro DESC;
