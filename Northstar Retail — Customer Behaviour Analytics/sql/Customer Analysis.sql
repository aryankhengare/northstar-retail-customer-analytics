use northstar_retail;

-- customer analysis

-- Write SQL queries to find:
-- 1. Total number of customers.
select count(distinct customer_id) as total_customers
from customers ;

-- 2. Total number of unique cities.
select count(distinct city) total_cities from customers;

-- 3. Customer count by city.
select city,count(distinct customer_id) as total_customers
from customers group by city order by total_customers desc;

-- 4. Customer count by customer segment.
select customer_segment,count(distinct customer_id) as total_customers
from customers group by customer_segment;


-- 5. Customers registered by year.
select   year(signup_date) year, count(distinct customer_id) as total_customers
from customers group by year order by year asc;

-- Task 2: Customer purchasing overview
-- Use the customers and orders tables to investigate:
-- 1. Number of customers who have placed at least one order.
SELECT COUNT(DISTINCT c.customer_id) AS customers_with_orders
FROM customers c
INNER JOIN orders o
    ON c.customer_id = o.customer_id
WHERE o.order_status <> 'Cancelled'
AND o.quantity_issue = 'Valid'
AND o.discount_issue = 'Valid';

-- 2. Number of customers who have never placed an order.
select count(distinct c.customer_id) as total_customers
from customers c left join orders o on c.customer_id=o.customer_id
and o.order_status<>"Cancelled" and o.discount_issue="Valid" and quantity_issue="Valid"
where o.order_id is null 
;

-- 3. Number of orders placed by each customer.
select c.customer_id,c.customer_name,count(distinct o.order_id) as total_orders
from orders o join customers c on o.customer_id=c.customer_id
where o.order_status<>"Cancelled" and  o.quantity_issue="Valid" and o.discount_issue="Valid"
group by c.customer_id,c.customer_name order by total_orders desc 
;

-- 4. Top 10 customers by number of orders.
select c.customer_id,c.customer_name,count(distinct o.order_id) as total_orders
from orders o join customers c on o.customer_id=c.customer_id
where o.order_status<>"Cancelled" and  o.quantity_issue="Valid" and o.discount_issue="Valid" 
group by c.customer_id,c.customer_name   order by total_orders desc limit 10
;


-- Customer Purchase Behaviour Analysis

-- How many customers purchased more than once?
with customerss as 
(
select c.customer_id , count(distinct o.order_id) as total_orders
from orders o join customers c on o.customer_id=c.customer_id
where o.order_status<>"Cancelled" and  o.quantity_issue="Valid" and o.discount_issue="Valid" 
group by c.customer_id
having total_orders > 1 
)
select count(*) as total_repeted_customers
from customerss c;

-- How many orders does an average customer place
with total_orders as
(select count(distinct order_id) as total_orders from orders
where order_status<>"Cancelled" and quantity_issue="Valid" and discount_issue="Valid" and customer_id is not null),
unique_customers as 
(
select count(distinct c.customer_id) as unique_custo 
from orders o join customers c on o.customer_id=c.customer_id
where order_status<>"Cancelled" and quantity_issue="Valid" and discount_issue="Valid"
AND c.customer_id IS NOT NULL
)
select t.total_orders/u.unique_custo
from total_orders t join unique_customers u ;

--   Who are the top 10 customers by total spending?
select c.customer_id,c.customer_name,round(sum(o.sales_amount),2) as total_sales
from orders o join customers c on o.customer_id=c.customer_id
where  o.order_status<>"Cancelled" and  o.quantity_issue="Valid" and o.discount_issue="Valid" 
group by c.customer_id,c.customer_name order by total_sales desc  limit 10;

 -- What is the average spending per customer?
with total_customers as
(
select count(distinct o.customer_id) as valid_customers, round(sum(o.sales_amount),2) as total_sales
from orders o where  o.order_status<>"Cancelled" and  o.quantity_issue="Valid" and o.discount_issue="Valid" and o.customer_id is not null
)
select round(total_sales/valid_customers,2) from total_customers;

-- Which customer segment generates the highest revenue?
select c.customer_segment,round(sum(o.sales_amount),2) as total_sales
from orders o  join customers c on c.customer_id=o.customer_id where  o.order_status<>"Cancelled" and  o.quantity_issue="Valid" and o.discount_issue="Valid" and o.customer_id is not null
group by c.customer_segment order by total_sales desc;

-- What percentage of customers return to purchase?
WITH customer_orders AS (
    SELECT
        customer_id,
        COUNT(DISTINCT order_id) AS total_orders
    FROM orders
    WHERE order_status <> 'Cancelled'
      AND quantity_issue = 'Valid'
      AND discount_issue = 'Valid'
      AND customer_id IS NOT NULL
    GROUP BY customer_id
),
repeat_customers AS (
    SELECT COUNT(*) AS repeat_count
    FROM customer_orders
    WHERE total_orders > 1
),
active_customers AS (
    SELECT COUNT(*) AS active_count
    FROM customer_orders
)
SELECT
    ROUND(
        r.repeat_count * 100.0 / a.active_count, 2
    ) AS repeat_purchase_rate
FROM repeat_customers r
CROSS JOIN active_customers a;

-- Which customers contribute most to total sales?
with total_sales as 
(
select round(sum(o.sales_amount),2) as total_sales
from orders  o 
where  o.order_status<>"Cancelled" and  o.quantity_issue="Valid" and o.discount_issue="Valid" AND o.customer_id IS NOT NULL
),
custo as (
select c.customer_id,c.customer_name,round(sum(o.sales_amount),2) as total_contro
from customers c join orders o on c.customer_id=o.customer_id join total_sales t 
where  o.order_status<>"Cancelled" and  o.quantity_issue="Valid" and o.discount_issue="Valid" 
group by c.customer_id,c.customer_name)
select  c.customer_id,c.customer_name,c.total_contro,ROUND(c.total_contro/t.total_sales*100,2) as contro_percentage
from custo c cross join total_sales t
 order by total_contro desc limit 10;
;

