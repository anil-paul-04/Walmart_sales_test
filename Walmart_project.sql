use Walmart_db

select * from Walmart;
select count(*) from Walmart;

-- distinct payment method 
select distinct payment_method from Walmart;

select payment_method,
count(*) 
from Walmart
group by payment_method;

select count(distinct branch)as Total_Branches from Walmart

select max(quantity) from Walmart

-- Business Problems 
-- 1) find the different payment method and number of tractions , number of quantity sold 

select 
	payment_method ,
	count(*) as no_of_payments, 
	sum(quantity) as total_quantity
from Walmart 
group by payment_method

-- 2) Indentify the Highest rated category in each branch, displaying the branch, category 
-- AVG Rating

select * 
from (
select 
Branch,
category, 
avg(rating) as avt_rating,
rank() over(partition by Branch order by avg(rating) desc)as high_rank
from Walmart
group by Branch,category) t 
WHERE high_rank = 1;

--3) indentify the busiest day for each branch based on the number of transaction 
with rank_ctc as (
select 
	Branch, 
	datename(WEEKDAY,[date]) AS day,
	count(*) as no_of_trans,
	rank() over(partition by Branch order by count(*) desc) as ranks
from Walmart
group by branch, 
datename(WEEKDAY,[date]))
select * from rank_ctc 
where ranks = 1

-- 4) calculate total quantity of items sold per payment method. List payment_method and total_quantity . 
select payment_method, 
sum(quantity)as total_qty
from Walmart
group by payment_method

-- 5) Determine the average , minimum and maximum rating of category  for each quanity. 
-- list the city, average_rating, min_rating and max_rating.
select 
	city,
	category,
	min(rating)as min_rating,
	max(rating)as max_rating,
	avg(rating)as avg_rating
from Walmart
group by city,category

-- 6) calculate the total profit for each category by considering total_profit as(unit_price * quantity * profit_margin) 
-- list category and total_profit , ordered from highest to lowest profit.
select 
category,
sum(total)as total_revenue,
--sum(unit_price*quantity*profit_margin) as total_profit
sum(total*profit_margin) as total_profit
from Walmart
group by category 
order by total_profit desc;

-- 7) Determine the most common payment	method for each Branch. Display branch and the preffered_payment_menthod.
with common_ctc as(
select 
branch,
payment_method,
count(*) as total_trns,
rank() over(partition by branch order by count(*) desc) as common_payment
from Walmart
group by branch,payment_method) 
select * 
from common_ctc 
where common_payment = 1

-- 8) categorise sales into 3 groups MORNING,AFTERNOON and EVENING
-- find out each of the shift and number of invoices 
select 
branch,
case 
	WHEN DATEPART(HOUR, CAST([time] as time)) < 12 THEN 'Morning'
	WHEN DATEPART(HOUR, CAST([time] as time)) BETWEEN 12 AND 17 THEN 'Afternoon'
	ELSE 'Evening'
END as shift_time,
count(*) total_trns
from Walmart
group by Branch,
case 
	WHEN DATEPART(HOUR, CAST([time] as time)) < 12 THEN 'Morning'
	WHEN DATEPART(HOUR, CAST([time] as time)) BETWEEN 12 AND 17 THEN 'Afternoon'
	ELSE 'Evening'
END

-- 9) Identify the 5 branch with the Highest decrease ration in 
-- revenue compare to last year(current year 2023 and last year 2022)

-- rdr = lastyear - currentyear / lastyear * 100 (formula of the ratio) 

select *,
 YEAR([date]) as fromated_date
from Walmart
	
-- REVENUE FOR YEAR 2022
with revenue_2022 as(
select
	branch,
	sum(total) as revenue
from Walmart
WHERE YEAR([date]) = 2022
group by branch)
,

-- REVENUE FOR YEAR 2023
revenue_2023 as (
select
	branch,
	sum(total) as revenue
from Walmart
WHERE YEAR([date]) = 2023
group by branch
)
select 
	ls.branch,
	ls.revenue as last_year_revenue,
	cs.revenue as cs_year_revenue
from revenue_2022  as ls
JOIN 
revenue_2023 as cs
on ls.branch  = cs.branch



select * from Walmart;