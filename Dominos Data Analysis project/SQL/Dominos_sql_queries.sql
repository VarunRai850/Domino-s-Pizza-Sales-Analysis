use dominos;

-- retrieve the total number of oders 

select count(order_no) as total_orders from orders;

-- calculate total revenue generated from pizza sales

select 
cast(sum(order_details.quantity * pizzas.price) as decimal (12,2))
from order_details join pizzas
on order_details.pizza_order_details = pizzas.pizza_order_details;

-- highest priced pizzas

select pizza_types.name, pizzas.price
from pizza_types join pizzas
on pizzas.pizza_name = pizza_types.pizza_name
where pizzas.price = (select max(price) from pizzas);

-- most common pizza size odered

select pizzas.size, count(order_details.quantity) as total_quantity
from pizzas join order_details
on pizzas.pizza_order_details = order_details.pizza_order_details
group by pizzas.size
order by total_quantity desc  limit 1;

-- top 5 most ordered pizzas with quantity

select pizza_types.name, count(order_details.quantity) as total_quantity
from pizzas join pizza_types
on pizzas.pizza_name = pizza_types.pizza_name
join order_details on order_details.pizza_order_details = pizzas.pizza_order_details
group by pizza_types.name order by total_quantity desc limit 5;
 
alter table orders
rename column outlet to outlet_name;

-- top 5 states as per order quantity

select outlet_dom.city, count(order_no) as total_orders
from orders join outlet_dom
on outlet_dom.outlet_name = orders.outlet_name
group by outlet_dom.city
order by total_orders desc limit 5;

-- top rated chef

select outlet_dom.chef_name, avg(orders.ratings) as ratings
from  orders join order_details
on orders.order_no = order_details.order_no
join outlet_dom on outlet_dom.outlet_name = orders.outlet_name
group by outlet_dom.chef_name
order by ratings desc limit 5;

-- total quantity of each pizza category ordered 

select pizza_types.category, count(order_details.quantity) as total_quantity
from pizzas join pizza_types
on pizzas.pizza_name = pizza_types.pizza_name
join order_details on order_details.pizza_order_details = pizzas.pizza_order_details
group by pizza_types.category;

-- distribution od orders by hour of the day

select hour(order_time) as per_hour , count(order_no) as total_orders from orders
group by per_hour ;

-- category wise distribution of pizzas

select category, count(name) as qty from pizza_types
group by category;

-- orders by date and the avg no of pizzas ordered per day

select round(avg(order_quantity),0) from
(select orders.order_date ,sum(order_details.quantity) as order_quantity
from orders join order_details
on orders.order_no = order_details.order_no
group by order_date) as order_quantity;

-- total orders per day / avg orders per day

select avg(total) from
(select date(order_date), count(order_no) as total from orders
group by date(order_date) ) as date_of_order;

-- top 3 pizza ordered based on revenue

select pizza_types.name,
sum(order_details.quantity * pizzas.price) as revenue
from pizzas join pizza_types
on pizzas.pizza_name = pizza_types.pizza_name
join order_details on order_details.pizza_order_details = pizzas.pizza_order_details
group by pizza_types.name order by revenue desc limit 3;

-- percentage calculation of each pizza type of total revenue


select pizza_types.category,
round( sum(order_details.quantity * pizzas.price) / 
(select cast(sum(order_details.quantity * pizzas.price) as decimal (12,2))
from order_details join pizzas
on order_details.pizza_order_details = pizzas.pizza_order_details) * 100,2) as revenue
from pizzas join pizza_types
on pizzas.pizza_name = pizza_types.pizza_name
join order_details on order_details.pizza_order_details = pizzas.pizza_order_details
group by pizza_types.category ;

-- highest sold pizza by each state.

with pizza_sales as(
select 
outlet_dom.city, pizza_types.name, count(order_details.quantity) as total_qty
from pizza_types join pizzas
on pizza_types.pizza_name = pizzas.pizza_name
join order_details
on order_details.Pizza_order_details = pizzas.pizza_order_details
join orders
on orders.order_no = order_details.order_no
join outlet_dom
on orders.outlet_name = outlet_dom.outlet_name
group by pizza_types.name, outlet_dom.city ),

ranked_sales as (
select 
      city,
      name,
      total_qty,
      row_number() over( partition by city order by total_qty desc ) as rn 
from pizza_sales )

select city, name , total_qty
from ranked_sales 
where rn = 1;

-- lowest sold pizza by each state.

with pizza_sales as(
select 
outlet_dom.city, pizza_types.name, count(order_details.quantity) as total_qty
from pizza_types join pizzas
on pizza_types.pizza_name = pizzas.pizza_name
join order_details
on order_details.Pizza_order_details = pizzas.pizza_order_details
join orders
on orders.order_no = order_details.order_no
join outlet_dom
on orders.outlet_name = outlet_dom.outlet_name
group by pizza_types.name, outlet_dom.city ),

ranked_sales as (
select 
      city,
      name,
      total_qty,
      row_number() over( partition by city order by total_qty asc ) as rn 
from pizza_sales )

select city, name , total_qty
from ranked_sales 
where rn = 1;

-- cumulative revenue generated overtime 

select order_date, 
sum(revenue) over ( order by order_date) as cum_revenue 
from 
(select orders.order_date,
sum(order_details.quantity * pizzas.price) as revenue 
from order_details join pizzas
on order_details.pizza_order_details = pizzas.pizza_order_details
join orders 
on orders.order_no = order_details.order_no
group by orders.order_date) as sales;


-- top 3 most ordered pizza types based on revenue for each pizza category

with revenue as 
(select pizza_types.category, pizza_types.name, sum(order_details.quantity * pizzas.price) as total_revenue
from pizza_types join pizzas
on pizzas.pizza_name = pizza_types.pizza_name
join order_details
on order_details.Pizza_order_details = pizzas.pizza_order_details
group by pizza_types.category, pizza_types.name) ,

ranked_revenue as
( select category, name, total_revenue, 
  row_number() over (partition by category order by total_revenue desc) as rev
  from revenue )
  
  select category, name, total_revenue
  from ranked_revenue
  where rev <= 3;
  
-- same as above in different approach
  
select category, name, total_revenue
from
(select category, name, total_revenue,
rank() over ( partition by category order by total_revenue desc) as rn
from
(select pizza_types.category, pizza_types.name, sum((order_details.quantity) * pizzas.price) as total_revenue
from pizza_types join pizzas
on pizzas.pizza_name = pizza_types.pizza_name
join order_details
on order_details.Pizza_order_details = pizzas.pizza_order_details
group by pizza_types.category, pizza_types.name)
 as a )
 as b
where rn <= 3 ; 

-- avg no of pizza per order

SELECT 
    SUM(quantity) / COUNT(DISTINCT order_id) AS avg_pizzas_per_order
FROM order_details;

-- state wise revenue 

select outlet_dom.city, cast(sum(order_details.quantity * pizzas.price) as decimal (10, 2)) as revenue
from order_details join pizzas
on order_details.Pizza_order_details = pizzas.pizza_order_details
join orders 
on orders.order_no = order_details.order_no
join outlet_dom
on orders.outlet_name = outlet_dom.outlet_name
group by outlet_dom.city;

-- total pizza sold

select sum(quantity) as total_pizza_sold from order_details;

-- avg value per order

with revenue as(
select 
cast(sum(order_details.quantity * pizzas.price) as decimal (12,2)) as total_revenue
from order_details join pizzas
on order_details.pizza_order_details = pizzas.pizza_order_details ), 

total_orders as  
(select 
count(order_no) as total_orders from orders) 

select (total_revenue / total_orders) as AOV from revenue, total_orders;

-- same as above with different approach

SELECT 
    ( 
        (SELECT CAST(SUM(od.quantity * p.price) AS DECIMAL(12,2))
         FROM order_details od
         JOIN pizzas p 
           ON od.pizza_order_details = p.pizza_order_details) 
      / 
        (SELECT COUNT(order_no) 
         FROM orders)
    ) AS avg_order_value;





















































