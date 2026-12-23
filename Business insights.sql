use pizza_place;

-- Q1. total revenue, total orders, pizzas sold and average order value
select round(sum(od.quantity * p.price), 2) as total_revenue,
count(distinct od.order_id) as total_orders,
sum(od.quantity) as pizzas_sold,
round(sum(od.quantity * p.price) / count(distinct od.order_id), 2) as avg_order_value
from order_details od
join pizzas p on od.pizza_id = p.pizza_id;

-- Q2. what period does the data cover and how many orders per day on average
select min(order_date) as first_day,
max(order_date) as last_day,
count(distinct order_date) as trading_days,
round(count(*) / count(distinct order_date), 1) as avg_orders_per_day
from orders;

-- Q3. how many pizza types in each category
select category, count(*) as pizza_types
from pizza_types
group by category
order by pizza_types desc;

-- Q4. min, max and average price for each size
select size, count(*) as pizza_variants,
min(price) as min_price,
max(price) as max_price,
round(avg(price), 2) as avg_price
from pizzas
group by size
order by avg_price;

-- Q5. top 5 pizzas by quantity sold
select pt.pizza_name, pt.category, sum(od.quantity) as quantity_sold
from order_details od
join pizzas p on od.pizza_id = p.pizza_id
join pizza_types pt on p.pizza_type_id = pt.pizza_type_id
group by pt.pizza_type_id, pt.pizza_name, pt.category
order by quantity_sold desc
limit 5;

-- Q6. 10 biggest orders by number of pizzas
select od.order_id, o.order_date, sum(od.quantity) as pizzas_in_order
from order_details od
join orders o on od.order_id = o.order_id
group by od.order_id, o.order_date
order by pizzas_in_order desc, od.order_id
limit 10;

-- Q7. revenue by category and its share of total revenue
select pt.category,
sum(od.quantity) as pizzas_sold,
round(sum(od.quantity * p.price), 2) as revenue,
round(sum(od.quantity * p.price) * 100 /
(select sum(od2.quantity * p2.price)
from order_details od2
join pizzas p2 on od2.pizza_id = p2.pizza_id), 1) as revenue_share_pct
from order_details od
join pizzas p on od.pizza_id = p.pizza_id
join pizza_types pt on p.pizza_type_id = pt.pizza_type_id
group by pt.category
order by revenue desc;

-- Q8. pizzas sold and revenue by size
select p.size, sum(od.quantity) as pizzas_sold,
round(sum(od.quantity * p.price), 2) as revenue
from order_details od
join pizzas p on od.pizza_id = p.pizza_id
group by p.size
order by revenue desc;

-- Q9. monthly orders and revenue (to check seasonality)
select date_format(o.order_date, '%Y-%m') as order_month,
count(distinct o.order_id) as orders,
round(sum(od.quantity * p.price), 2) as revenue
from orders o
join order_details od on o.order_id = od.order_id
join pizzas p on od.pizza_id = p.pizza_id
group by date_format(o.order_date, '%Y-%m')
order by order_month;

-- Q10. orders and revenue for each day of the week
select dayname(o.order_date) as day_name,
count(distinct o.order_id) as orders,
round(sum(od.quantity * p.price), 2) as revenue
from orders o
join order_details od on o.order_id = od.order_id
join pizzas p on od.pizza_id = p.pizza_id
group by dayofweek(o.order_date), dayname(o.order_date)
order by dayofweek(o.order_date);

-- Q11. which hours of the day are the busiest
select hour(o.order_time) as hour_of_day,
count(distinct o.order_id) as orders,
round(sum(od.quantity * p.price), 2) as revenue
from orders o
join order_details od on o.order_id = od.order_id
join pizzas p on od.pizza_id = p.pizza_id
group by hour(o.order_time)
order by orders desc;

-- Q12. group orders by number of pizzas (1, 2-3, 4+) and see how much each group is worth
select case when t.pizzas_in_order = 1 then '1 pizza'
when t.pizzas_in_order between 2 and 3 then '2-3 pizzas'
else '4+ pizzas' end as order_size,
count(*) as orders,
round(sum(t.order_value), 2) as revenue,
round(avg(t.order_value), 2) as avg_order_value
from (
select od.order_id,
sum(od.quantity) as pizzas_in_order,
sum(od.quantity * p.price) as order_value
from order_details od
join pizzas p on od.pizza_id = p.pizza_id
group by od.order_id
) t
group by order_size
order by min(t.pizzas_in_order);

-- Q13. revenue from budget, standard and premium priced pizzas
select case when p.price < 14 then 'Budget (under $14)'
when p.price < 20 then 'Standard ($14-19.99)'
else 'Premium ($20+)' end as price_tier,
sum(od.quantity) as pizzas_sold,
round(sum(od.quantity * p.price), 2) as revenue
from order_details od
join pizzas p on od.pizza_id = p.pizza_id
group by price_tier
order by revenue desc;

-- Q14. weekend vs weekday, average revenue per day
select case when dayofweek(o.order_date) in (1, 7) then 'Weekend' else 'Weekday' end as day_type,
count(distinct o.order_date) as days,
round(sum(od.quantity * p.price), 2) as revenue,
round(sum(od.quantity * p.price) / count(distinct o.order_date), 2) as avg_revenue_per_day
from orders o
join order_details od on o.order_id = od.order_id
join pizzas p on od.pizza_id = p.pizza_id
group by day_type;

-- Q15. 10 best days by revenue with their 7 day moving average
with daily as (
    select o.order_date, sum(od.quantity * p.price) as revenue
    from orders o
    join order_details od on o.order_id = od.order_id
    join pizzas p on od.pizza_id = p.pizza_id
    group by o.order_date
),
moving as (
    select order_date, revenue,
    avg(revenue) over (order by order_date rows between 6 preceding and current row) as moving_avg_7d
    from daily
)
select order_date, dayname(order_date) as day_name,
round(revenue, 2) as revenue,
round(moving_avg_7d, 2) as moving_avg_7d
from moving
order by revenue desc
limit 10;