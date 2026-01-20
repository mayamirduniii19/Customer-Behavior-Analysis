
select gender, sum(purchase_amount) as revenue
from customer 
group by gender


select customer_id, purchase_amount
from customer
where discount_applied ='Yes' and purchase_amount >=(select avg(purchase_amount) from customer)


--which are the top 5 products with the highest avergae review rating?
select item_purchased, avg(review_rating) as "Average Product Rating"
from customer
group by item_purchased
order by avg(review_rating) desc
limit 5


--compare the average purchase amount between standard and express shipping
select shipping_type,
round(avg(purchase_amount))
from customer
where shipping_type in ('Standard', 'Express')
group by shipping_type


--Do subscribed customers spend more? Compare the average spend and total revenue between subscribers and non-subscribers

select subscription_status,
count(customer_id) as total_cus,
round(avg(purchase_amount),2) as average_spend,
round(sum(purchase_amount),2) as total_revenue
from customer
group by subscription_status
order by total_revenue, average_spend

--which 5 products have the highest percentage of purchases with discouts applied
select item_purchased,
round(sum (case when discount_applied ='Yes' then 1 else 0 end) ::numeric / count(*) *100,2) as discount_rate
from customer
group by item_purchased
order by discount_rate desc
limit 5

--segment customers into new, returning and loyal based on their total number of previous purchases and how the count of each segment
with customer_type as (
select customer_id, previous_purchases,
case 
	when previous_purchases = 1 then 'New'
	when previous_purchases between 2 and 10 then 'Returning'
	else 'loyal'
	end as customer_segment
from customer
)
select customer_segment, count(*) as "Number of customers"
from customer_type
group by customer_segment


--what are  the top 3 most purchased products within each category
with item_counts as (
select category,
item_purchased,
count(customer_id) as total_orders,
row_number() over(partition by category order by count( customer_id) desc) as item_rank
from customer
group by category, item_purchased

)
select item_rank, category, item_purchased, total_orders
from item_counts
where item_rank<=3

--are customers who are repeated buyers (more than 5 previous purchaes) alo likely to subscribe
select subscription_status,
count(customer_id) as repeat_buyers
from customer
where previous_purchases > 5
group by subscription_status


--what is the revenue contribution of each age group
select age_group, sum(purchase_amount) as total_revenue
from customer
group by age_group
order by total_revenue desc