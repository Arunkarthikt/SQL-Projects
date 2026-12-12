CREATE TABLE categories (
    CategoryID INT PRIMARY KEY,
    CategoryName VARCHAR(45) NOT NULL
);
select  * from categories;
CREATE TABLE countries (
    CountryID INT PRIMARY KEY,
    CountryName VARCHAR(45) NOT NULL,
    CountryCode VARCHAR(2) NOT NULL
);
CREATE TABLE cities (
    CityID INT PRIMARY KEY,
    CityName VARCHAR(45) NOT NULL,
    Zipcode DECIMAL(5,0),
    CountryID INT,
    FOREIGN KEY (CountryID) REFERENCES countries(CountryID)
);
CREATE TABLE customers (
    CustomerID INT PRIMARY KEY,
    FirstName VARCHAR(45) NOT NULL,
    LastName VARCHAR(45) NOT NULL,
    CityID INT,
    Address VARCHAR(500),
    FOREIGN KEY (CityID) REFERENCES cities(CityID)
);
 customers CASCADE;
CREATE TABLE employees (
    EmployeeID INT PRIMARY KEY,
    FirstName VARCHAR(45) NOT NULL,
    MiddleInitial VARCHAR(1),
    LastName VARCHAR(45) NOT NULL,
    BirthDate DATE,
    Gender VARCHAR(10),
    CityID INT,
    HireDate DATE,
    FOREIGN KEY (CityID) REFERENCES cities(CityID)
); select * from employees;
CREATE TABLE products (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(45) NOT NULL,
    Price DECIMAL(4,0),
    CategoryID INT,
    Class VARCHAR(15),
    ModifyDate DATE,
    Resistant VARCHAR(15),
    IsAllergic VARCHAR(10),
    VitalityDays DECIMAL(3,0),
    FOREIGN KEY (CategoryID) REFERENCES categories(CategoryID)
);
CREATE TABLE sales (
    SalesID INT PRIMARY KEY,
    SalesPersonID INT,
    CustomerID INT,
    ProductID INT,
    Quantity INT,
	SalesDate DATE,
    FOREIGN KEY (SalesPersonID) REFERENCES employees(EmployeeID),
    FOREIGN KEY (CustomerID) REFERENCES customers(CustomerID),
    FOREIGN KEY (ProductID) REFERENCES products(ProductID)
);
SELECT * FROM SALES;
DROP TABLE SALES;
SELECT * FROM CUSTOMERS;
delete from sales where SalesDate isnull;
---Calculate total sales for each month.
select 
To_char(SalesDate,'month') as month,
count(quantity)as total_sales
from sales
group by month
order by total_sales desc;
-----Compare sales performance across different product categories each month.
WITH monthly_cat AS (
  SELECT
    c.categoryname,
    TO_CHAR(s.SalesDate, 'month') AS month,
    COUNT(s.Quantity) AS total_quantity,
    SUM(s.Quantity * p.price) AS total_revenue
  FROM sales s
  INNER JOIN products p 
    ON p.productid = s.productid
  INNER JOIN categories c 
    ON c.categoryid = p.categoryid
  GROUP BY
    c.categoryname,
    TO_CHAR(s.SalesDate,'month')
)
SELECT
  categoryname,
  month,
  total_quantity,
  total_revenue,
  SUM(total_revenue) OVER (PARTITION BY month) AS month_total_revenue
FROM monthly_cat
ORDER BY month, month_total_revenue DESC;
-----Rank products based on total sales revenue.
WITH revenue_cte AS (
SELECT
p.productName,
count(s.Quantity) as total,
    SUM(s.Quantity * p.price) AS total_revenue
  FROM sales s
  left join products p 
    ON p.productid = s.productid
group by  productname)
select
*,
dense_rank() over(order by total_revenue desc) as rank
from revenue_cte;
-----Analyze average order value and basket size.
select 
SUM(s.Quantity * p.price)/
count(distinct c.customerid)AS total_revenue
from sales S
inner join customers c on 
c.customerid=s.customerid
JOIN products p ON p.productid = s.productid;
---Identify repeat customers versus one-time buyers.
select customerid
from sales
group by customerid
having count(customerid)>1;
select * from customers;
----Calculate total sales attributed to each salesperson. and rank 
select 
CONCAT(e.firstname,' ',e.lastname) as fullname,
count(s.quantity)as total,
sum(s.quantity*p.price) as total_revenue
from sales s
inner join employees e on s.salespersonid=e.employeeid
inner join products p on p.productid=s.productid
group by fullname
-----Analyze sales trends based on individual salesperson contributions over time.
WITH trend AS (
    SELECT 
        CONCAT(e.firstname,' ',e.lastname) AS fullname,
        EXTRACT(MONTH FROM s.salesdate) AS month,
        COUNT(s.quantity) AS total_orders,
        SUM(s.quantity * p.price) AS total_revenue
    FROM sales s
    INNER JOIN employees e 
        ON s.salespersonid = e.employeeid
    INNER JOIN products p 
        ON p.productid = s.productid
    GROUP BY fullname,month      
)
SELECT
    fullname,
    month,
    total_orders,
    total_revenue,
    LAG(total_revenue) 
        OVER (PARTITION BY fullname ORDER BY month) AS prev_month_revenue,
    total_revenue -
    LAG(total_revenue) 
        OVER (PARTITION BY fullname ORDER BY month) AS revenue_growth
FROM trend
ORDER BY fullname, month;
----Map sales data to specific cities
select c.cityname,
COUNT(s.quantity) AS total_orders
from sales s
 INNER JOIN employees e 
        ON s.salespersonid = e.employeeid
inner join cities c on c.cityid=e.cityid
group by c.cityname
order by total_orders desc
---------top 10 customer in citywise
with rr as(
select 
CONCAT(cu.firstname,' ',cu.lastname) as fullname,
c.cityname,
COUNT(s.quantity) AS total_orders
from sales s
inner join customers cu on s.customerid=cu.customerid
INNER JOIN employees e 
        ON s.salespersonid = e.employeeid
inner join cities c on c.cityid=e.cityid
group by fullname ,c.cityname
)
select fullname,
cityname,
total_orders,
sum(total_orders)
over(partition by cityname) as city_total_orders
from rr 
order by total_orders


