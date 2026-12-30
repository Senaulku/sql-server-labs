USE BikeStores;
GO
--1
SELECT DISTINCT state 
FROM sales.customers;
GO
--2
SELECT product_name, brand_id, model_year, list_price 
FROM production.products 
WHERE category_id = 7 
  AND NOT brand_id = 9 
  AND (model_year = 2017 OR model_year = 2018);
GO
--3
SELECT order_id, order_date, order_status 
FROM sales.orders 
WHERE shipped_date IS NULL 
  AND store_id = 3;
GO
--4
SELECT sales.orders.order_id, 
       sales.orders.order_date, 
       sales.customers.first_name, 
       sales.customers.last_name 
FROM sales.orders, sales.customers 
WHERE sales.orders.customer_id = sales.customers.customer_id 
  AND sales.customers.state = 'CA' 
  AND sales.orders.order_status = 3;
GO
--5
SELECT DISTINCT production.products.product_name 
FROM sales.order_items, production.products, production.brands 
WHERE sales.order_items.product_id = production.products.product_id 
  AND production.products.brand_id = production.brands.brand_id 
  AND production.brands.brand_name = 'Haro' 
  AND sales.order_items.quantity = 2;
GO
--6
SELECT * FROM sales.customers 
WHERE email = 'ayse.yilmaz@example.com';
GO

INSERT INTO sales.customers (first_name, last_name, email, street, city, state, zip_code, phone) 
VALUES ('Ayse', 'Yilmaz', 'ayse.yilmaz@example.com', 'Meselik Kampusu', 'Eskisehir', 'ES', '26040', NULL);
GO

SELECT * FROM sales.customers 
WHERE email = 'ayse.yilmaz@example.com';
GO
--7
SELECT customer_id FROM sales.customers WHERE email = 'ayse.yilmaz@example.com';
SELECT staff_id, store_id FROM sales.staffs WHERE first_name = 'Venita' AND last_name = 'Daniel';
GO

INSERT INTO sales.orders (customer_id, order_status, order_date, required_date, shipped_date, store_id, staff_id) 
VALUES (1446, 1, '2026-11-02', '2026-11-09', NULL, 2, 7);
GO

SELECT sales.orders.*, sales.customers.first_name, sales.customers.last_name 
FROM sales.orders, sales.customers 
WHERE sales.orders.customer_id = sales.customers.customer_id 
  AND sales.customers.email = 'ayse.yilmaz@example.com';
GO
--8
SELECT product_id, product_name, list_price 
FROM production.products 
WHERE brand_id = 3 AND model_year = 2018;
GO

UPDATE production.products 
SET list_price = list_price * 1.10 
WHERE brand_id = 3 AND model_year = 2018;
GO

SELECT product_id, product_name, list_price 
FROM production.products 
WHERE brand_id = 3 AND model_year = 2018;
GO
--9
SELECT customer_id, first_name, last_name, phone, email 
FROM sales.customers 
WHERE first_name = 'Candis' AND last_name = 'Harding';
GO

UPDATE sales.customers 
SET phone = '(518) 555-0101', email = 'candis.harding@example.com' 
WHERE first_name = 'Candis' AND last_name = 'Harding' AND phone IS NULL;
GO

SELECT customer_id, first_name, last_name, phone, email 
FROM sales.customers 
WHERE first_name = 'Candis' AND last_name = 'Harding';
GO
--10
SELECT * 
FROM sales.orders 
WHERE store_id = 3 AND (order_status = 1 OR order_status = 3);
GO

DELETE FROM sales.orders 
WHERE store_id = 3 AND (order_status = 1 OR order_status = 3);
GO

SELECT * 
FROM sales.orders 
WHERE store_id = 3 AND (order_status = 1 OR order_status = 3);
GO
