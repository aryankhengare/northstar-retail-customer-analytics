use northstar_retail;

-- Question 1 – Total Orders
-- Calculate the total number of orders available in the database.
-- Concepts: COUNT()
select count(*) from orders;

-- Question 2 – Total Sales Revenue
-- Calculate total sales revenue from valid completed orders.
-- Concepts: SUM(), WHERE
select round(sum(sales_amount),2) as total_sales from orders
where  order_status="Delivered" and quantity_issue="Valid" and discount_issue="Valid" ;-- and customer_id is not null;

-- Question 3 – Average Order Value (AOV)
-- Calculate the average order value using valid completed orders.
-- Concepts: AVG()
select round(avg(sales_amount),2) as avg_order_value 
from orders
where  order_status="Delivered" and quantity_issue="Valid" and discount_issue="Valid";

-- Question 4 – Orders by Status
-- Show the total number of orders under each status.
-- Concepts: GROUP BY, COUNT()
select order_status,count(order_id) as total_orders
from orders group by order_status order by total_orders desc
;

-- Question 5 – Top 10 Products by Sales
-- Find the top 10 products generating the highest sales revenue.
-- Required output:
-- - Product ID
-- - Product name
-- - Category
-- - Total sales
-- Concepts: JOIN, GROUP BY, ORDER BY, LIMIT
select p.product_id,p.product_name,p.category,round(sum(o.sales_amount),2) as total_sales
from orders o join product p on o.product_id=p.product_id
where  o.order_status="Delivered" and o.quantity_issue="Valid" and o.discount_issue="Valid"
group by p.product_id,p.product_name,p.category
order by total_sales desc limit 10 ;

-- Question 6 – Top 5 Cities by Customer Count
-- Find the top 5 cities with the highest number of customers.
-- Required output:
-- - City
-- - Total customers
-- Concepts: JOIN, GROUP BY, ORDER BY, LIMIT
select city,count(customer_id) as total_customers
from customers group by city order
 by total_customers desc limit 5;
 
-- Question 7 – Monthly Sales Trend
-- Calculate monthly sales revenue and identify how sales change over time.
-- Required output:
-- - Month
-- - Total sales
-- Concepts: Date functions, GROUP BY, ORDER BY
select date_format(order_date,"%Y-%m") as month,
round(sum(sales_amount),2) as total_sales
from orders o
where  o.order_status="Delivered" and o.quantity_issue="Valid" and o.discount_issue="Valid" and o.order_date is not null
group by month order by month ;

-- Question 8 – Return Rate
-- Calculate the percentage of completed orders that have been returned.
-- Important: Count distinct returned orders, not individual return records.
-- Concepts: JOIN, COUNT(DISTINCT), percentage calculation.
with right_orders as 
(select count(distinct order_id) as valid_orders
from orders where quantity_issue="Valid" and discount_issue="Valid"
and order_status<>"Cancelled")
,
right_return_orders as
(select count(distinct o.order_id) as matched_order
from orders o join returns r on o.order_id=r.order_id
where quantity_issue="Valid" and discount_issue="Valid"
and order_status="Returned")
select round((rr.matched_order/ro.valid_orders*100),2)
as return_percentage
from right_return_orders rr join right_orders ro;

