-- Customer Behaviour Analytics
-- Task 1 — Customer Spending Classification
-- Management wants to understand how customers are distributed by their total spending.
-- Your assignment:
-- Classify customers into three categories based on their total valid spending:
-- - High Value: Spending above ₹200,000
-- - Medium Value: Spending from ₹100,000 to ₹200,000 (inclusive)
-- - Low Value: Spending below ₹100,000
with customer_category as
(select c.customer_id,c.customer_name,round(sum(o.sales_amount),2) as total_sales,
case 
when round(sum(o.sales_amount),2) >200000 then "High Value"
when round(sum(o.sales_amount),2) between 100000 and 200000 then "Medium Value"
when round(sum(o.sales_amount),2) <100000 then "Low Value"
end as customer_life_time_value
from customers c join orders o on c.customer_id=o.customer_id
where  o.order_status<>"Cancelled" and  o.quantity_issue="Valid" and o.discount_issue="Valid" 
and c.customer_id is not null group by c.customer_id,c.customer_name order by total_sales desc)
select customer_life_time_value,count(*)  as total_customers from customer_category
group by customer_life_time_value order by total_customers desc;


-- Task 2: Purchase Frequency Analysis
-- Classify customers based on their number of valid orders.
-- Category	Valid orders
-- One-time Customer	1
-- Occasional Customer	2–4
-- Frequent Customer	5 or more
with customer_order_frequency as 
(select c.customer_id,c.customer_name,count(distinct o.order_id) as total_orders,
case 
when count(distinct o.order_id) = 1 then "One-Time-Customer"
when count(distinct o.order_id) between 2 and 4 then "Occasional-Customer"
when count(distinct o.order_id) >=5 then "Frequent Customer"
end as customer_frequency
from customers c join orders o on c.customer_id=o.customer_id
where  o.order_status<>"Cancelled" and  o.quantity_issue="Valid" and o.discount_issue="Valid" 
and c.customer_id is not null group by c.customer_id,c.customer_name order by total_orders desc)
select customer_frequency , count(*) as total_customers
from customer_order_frequency group by customer_frequency ;


-- Task 3: Identify High-Value Customers
-- Management wants to identify customers who generate substantial revenue.
-- Assignment: Find the Top 20 customers by total valid spending.
-- Required columns:
-- - Customer ID
-- - Customer name
-- - Total spending
-- - Total number of valid orders
select c.customer_id,c.customer_name,round(sum(o.sales_amount),2) as total_spending,count(distinct o.order_id) as total_orders
from customers c join orders o on c.customer_id=o.customer_id
where  o.order_status<>"Cancelled" and  o.quantity_issue="Valid" and o.discount_issue="Valid" 
and c.customer_id is not null group by c.customer_id,c.customer_name order by total_spending desc limit 20;


-- Task 4: Customer Retention Analysis
-- Management wants to understand whether customers continue purchasing over time.
-- Calculate:
-- 1. Customers who purchased in January–June 2025.
-- 2. Customers who purchased in July–December 2025.
-- 3. Customers who purchased in both periods.

with jan_to_june_2025 as 
(select count(distinct o.customer_id ) as jan_to_june_2025
from orders o where o.order_date >= "2025-01-01" and o.order_date < "2025-07-01"
and  o.order_status<>"Cancelled" and  o.quantity_issue="Valid" and o.discount_issue="Valid" 
and o.customer_id is not null)
,
july_to_dec_2025 as
(select count(distinct o.customer_id ) as july_to_dec_2025 
from orders o where o.order_date >= "2025-07-01" and o.order_date < "2026-01-01"
and  o.order_status<>"Cancelled" and  o.quantity_issue="Valid" and o.discount_issue="Valid" 
and o.customer_id is not null)
,
customers_both_periods AS (
    SELECT COUNT(*) AS customers_both
    FROM (
        SELECT customer_id
        FROM orders
        WHERE order_date >= '2025-01-01'
          AND order_date < '2026-01-01'
          AND order_status <> 'Cancelled'
          AND quantity_issue = 'Valid'
          AND discount_issue = 'Valid'
          AND customer_id IS NOT NULL
        GROUP BY customer_id
        HAVING
            SUM(CASE WHEN order_date < '2025-07-01'
                     THEN 1 ELSE 0 END) > 0
            AND
            SUM(CASE WHEN order_date >= '2025-07-01'
                     THEN 1 ELSE 0 END) > 0
    ) x
)
select c24.jan_to_june_2025,c25.july_to_dec_2025,c2425.customers_both
from  jan_to_june_2025 c24 join july_to_dec_2025 c25 join customers_both_periods c2425;



