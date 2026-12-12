CREATE TABLE public.city
(
	city_id	INT PRIMARY KEY,
	city_name VARCHAR(15) not null,	
	population	BIGINT,
	estimated_rent	FLOAT,
	city_rank INT
);

CREATE TABLE public.customers
(
	customer_id INT PRIMARY KEY,	
	customer_name VARCHAR(25),	
	city_id INT
);
drop table customers cascade;

CREATE TABLE public.products
(
	product_id	INT PRIMARY KEY,
	product_name VARCHAR(35),	
	Price float
);


CREATE TABLE public.sales
(
	sale_id	INT PRIMARY KEY,
	sale_date	date,
	product_id	INT,
	customer_id	INT,
	total int,
	rating INT 
);
drop table sales cascade;
alter table sales alter column total total int;
ALTER TABLE sales
ALTER COLUMN total TYPE INT;

select * from customers;
select * from city;
select * from sales;
select * from products;
select  * from customers
customer_id IS null
or
customer_name is null
or
city_id is null;
SELECT *
FROM customers
WHERE customer_id IS NULL
   OR customer_name IS NULL
   OR city_id IS NULL;

   SELECT COUNT(*) AS count_no_nulls
FROM customers
WHERE customer_id IS  NULL
  OR customer_name IS NULL
  OR city_id IS  NULL;


SELECT COUNT(*) AS count_any_null
FROM sales
WHERE sale_id    IS NULL
   OR sale_date  IS NULL
   OR product_id IS NULL
   OR total      IS NULL
   OR rating     IS NULL;

SELECT COUNT(*) AS COUUNT_NULL
FROM products
where 
product_name IS NULL
OR
price IS NULL ;

SELECT COUNT(*) AS COUNT_NULL
FROM City
where city_name IS NULL
OR
population IS NULL
OR
estimated_rent IS NULL
OR 
city_rank IS NULL;
--------- TOTAL REVENUE IN CITY YEAR 2023 IN QUARTER=4
SELECT 
  ci.city_name,
  SUM(s.total) AS total_revenue
FROM sales s
INNER JOIN customers c
  ON s.customer_id = c.customer_id
inner join city ci on
c.city_id=ci.city_id
where extract(year from sale_date) =2023
and 
extract (quarter from sale_date)=4
GROUP BY ci.city_name order by total_revenue desc
;
---- total revenue city
SELECT 
  ci.city_name,
  extract (year from s.sale_date) as years,
  SUM(s.total) AS total_revenue
FROM sales s
INNER JOIN customers c
  ON s.customer_id = c.customer_id
INNER JOIN city ci
  ON c.city_id = ci.city_id
GROUP BY ci.city_name ,2 
order by 2;
--- total order count by  product
select 
p.product_name,
count(s.sale_id) as total_count 
from sales s
left join products p on
p.product_id=s.product_id
group by p.product_name
order by total_count desc;
-------  total_reveunue and customer count
SELECT 
  ci.city_name,
  SUM(s.total) AS total_revenue,
  count(distinct c.customer_id) as customer_count,
  AVG(s.total)as averge
FROM sales s
INNER JOIN customers c
  ON s.customer_id = c.customer_id
INNER JOIN city ci
  ON c.city_id = ci.city_id
GROUP BY ci.city_name order by total_revenue desc;
------ top selling product  and cit wise top 3 product rank
WITH ranked_sales AS (
    SELECT 
        p.product_id,
        p.product_name,
        o.city_name,
        COUNT(s.sale_id) AS total_sales,
        DENSE_RANK() OVER (
            PARTITION BY o.city_name
            ORDER BY COUNT(s.sale_id) DESC
        ) AS ranks
    FROM sales s
    INNER JOIN products p ON p.product_id = s.product_id
    INNER JOIN customers c ON c.customer_id = s.customer_id
    INNER JOIN city o ON c.city_id = o.city_id
    GROUP BY p.product_id, p.product_name, o.city_name
)
SELECT *
FROM ranked_sales
WHERE ranks <= 3
ORDER BY city_name, total_sales DESC;
--

SELECT
  o.city_name,
  EXTRACT(YEAR FROM s.sale_date) AS years,
  EXTRACT(MONTH FROM s.sale_date) AS months,
  SUM(s.total) AS total_sales,
  LAG(SUM(s.total) OVER (
    PARTITION BY o.city_name
    ORDER BY EXTRACT(YEAR FROM s.sale_date),
             EXTRACT(MONTH FROM s.sale_date)
  ) AS last_month_sales,
  SUM(s.total)
    - COALESCE(
        LAG(SUM(s.total), 1) OVER (
          PARTITION BY o.city_name
          ORDER BY EXTRACT(YEAR FROM s.sale_date),
                   EXTRACT(MONTH FROM s.sale_date)
        ),
        0
      ) AS diff_from_last_month
FROM sales s
INNER JOIN customers c ON c.customer_id = s.customer_id
INNER JOIN city o ON o.city_id = c.city_id
GROUP BY
  o.city_name,
  EXTRACT(YEAR FROM s.sale_date),
  EXTRACT(MONTH FROM s.sale_date)
ORDER BY
  o.city_name,
  years,
  months;
---- avg sales in city
SELECT
  o.city_name,
  AVG(s.total) AS average_sales_per_customer
FROM
  sales s
INNER JOIN customers c ON c.customer_id = s.customer_id
INNER JOIN city o ON o.city_id = c.city_id
GROUP BY
  o.city_name;
---total customer in city
select *from city;
SELECT
  o.city_name,
  COUNT(DISTINCT c.customer_id) AS total_customers
FROM
  customers c
INNER JOIN city o ON o.city_id = c.city_id
GROUP BY
  o.city_name;


 SELECT 
ci.city_name,
SUM(s.total) AS total_revenue
FROM sales s
INNER JOIN customers c
  ON s.customer_id = c.customer_id
INNER JOIN city ci
  ON c.city_id = ci.city_id
GROUP BY ci.city_name
order by total_revenue desc;



SELECT 
	city_name,
	ROUND(
	(population * 0.25)/1000000, 
	2) as coffee_consumers_in_millions,
	city_rank
FROM city
ORDER BY 2 DESC

  


  





