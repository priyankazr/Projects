select *
from project.pizza_data;

ALTER TABLE project.pizza_data
RENAME COLUMN `Restaurant Avg Time` to `Resto_Avg_Time`;

SELECT Order_ID, Resto_Name, Location, Order_Time, Delivery_Time, 
Delivery_Duration, Pizza_Size, Pizza_Type, Toppings_Count, Distance, 
Traffic_Level, Payment_Method, Peak_Hour, Weekend, Delivery_Efficiency, 
Topping_Density, Order_Month, Payment_Category, Estimated_Duration, Delay_min, 
Delay, Pizza_Complexity, Traffic_Impact, Order_Hour, Resto_Avg_Time
FROM PROJECT.PIZZA_DATA
WHERE Order_ID IS NULL OR '' OR '%n/a%'OR
Resto_Name IS NULL OR ' ' OR '%n/a%' or
Location IS NULL OR ' ' OR '%n/a%' OR
Order_Time IS NULL OR ' ' OR '%n/a%' OR
Delivery_Time IS NULL OR ' ' OR '%n/a%' OR
delivery_duration IS NULL OR '' OR '%n/a%';

-- PRODUCT COMPLEXITY AND DELIVERY TREND
#delivery performance based on pizza size and complexity
SELECT pizza_size, ROUND(avg(delivery_duration),2) as duration_del_avg, 
ROUND(avg(delivery_efficiency),2) as efficiency_avg
FROM project.pizza_data
GROUP BY pizza_size
order by duration_del_avg DESC, efficiency_avg DESC;

CREATE VIEW vw_pizza_size_performance AS
SELECT
    pizza_size,
    ROUND(AVG(delivery_duration), 2) AS duration_del_avg,
    ROUND(AVG(delivery_efficiency), 2) AS efficiency_avg
FROM project.pizza_data
GROUP BY pizza_size;

#Pizza Type Delivery Performance Trend
SELECT pizza_type, round(avg(delivery_duration),2) as delivery_avg
FROM project.pizza_data
GROUP BY pizza_type
ORDER BY delivery_avg DESC;

#Topping based Delivery Analysis
SELECT 
CASE 
	WHEN toppings_count BETWEEN 1 and 2 THEN 'Basic'
    WHEN toppings_count = 3 THEN 'Standard'
    ELSE 'Premium'
END AS pizza_toppings_cat
, round(avg(delivery_duration),2) as delivery_average, 
round(avg(topping_density),2) as density_avg
FROM project.pizza_data
GROUP BY pizza_toppings_cat
ORDER BY delivery_average DESC, density_avg DESC;

#estimated duration based on pizza complexity and sizes
SELECT 
CASE 
	WHEN PIZZA_COMPLEXITY BETWEEN 1 AND 3 THEN 'simple'
    WHEN PIZZA_COMPLEXITY BETWEEN 4 AND 8 THEN 'moderate'
    WHEN PIZZA_COMPLEXITY BETWEEN 9 AND 20 THEN 'complex'
END AS complexity_category, 
pizza_size, round(avg(estimated_duration),2) as estimated_dur_avg
FROM PROJECT.PIZZA_DATA
GROUP BY complexity_category, pizza_size
ORDER BY estimated_dur_avg DESC;

#HIGH ORDER HOUR AND RESTAURANT AVAILABILITY
SELECT order_hour, count(*) as total_order, PEAK_HOUR
FROM project.pizza_data
GROUP BY order_hour, PEAK_HOUR
ORDER BY total_order DESC
;

#Order Hour & Total Orders based on Peak Hour
WITH peak as (
SELECT order_hour, count(*) as total_order, PEAK_HOUR
FROM project.pizza_data
GROUP BY order_hour, PEAK_HOUR
ORDER BY total_order DESC)

SELECT count(peak_hour) as peak_total
from peak
where peak_hour = 'TRUE';

#Difference between Delivery Duration Average Within Operational Hour
SELECT order_hour, avg(delivery_duration) as del_dur_avg
FROM project.pizza_data
GROUP BY order_hour;


WITH hourly_delivery as (
SELECT order_hour, ROUND(avg(delivery_duration),2) as del_dur_avg
FROM project.pizza_data
GROUP BY order_hour)

SELECT order_hour, del_dur_avg, LAG(del_dur_avg) OVER(ORDER BY order_hour) as 
prev_dur_avg, del_dur_avg - LAG(del_dur_avg) OVER(ORDER BY order_hour) as duration_difference
FROM hourly_delivery
order by order_hour ASC;

#Faster Delivery Duration Average Within Duration Difference
WITH hourly_delivery as (
SELECT order_hour, ROUND(avg(delivery_duration),2) as del_dur_avg
FROM project.pizza_data
GROUP BY order_hour),

DELIVERY_DIFFERENCE AS(
SELECT order_hour, del_dur_avg, LAG(del_dur_avg) OVER(ORDER BY order_hour) as 
prev_dur_avg, del_dur_avg - LAG(del_dur_avg) OVER(ORDER BY order_hour) as duration_difference
FROM hourly_delivery
order by order_hour ASC)

SELECT *
FROM delivery_difference
HAVING duration_difference < 0;

#Orders Comparisson between Weekday and Weekend
SELECT 
CASE
	WHEN weekend = 'false' then 'weekday'
    ELSE 'weekend'
END AS week_type, LAG(count(*)) over() as prev_total,
count(*) as order_total
from project.pizza_data
GROUP BY week_type;

#Percentage of between Weekday and Weekend Order Comparisson
WITH difference_percentage as (
SELECT 
CASE
	WHEN weekend = 'false' then 'weekday'
    ELSE 'weekend'
END AS week_type, LAG(count(*)) over() as prev_total,
count(*) as order_total
from project.pizza_data
GROUP BY week_type)

SELECT week_type, (prev_total-order_total)/prev_total as diff_percentage
FROM difference_percentage;

#Restaurant Delivery Efficiency by Hour Type
SELECT 
CASE 
	WHEN peak_hour = 'TRUE' THEN 'Peak-Hour'
    ELSE 'Regular_Hours'
END AS hour_type,
round(avg(delivery_efficiency),2) as avg_delivery_per_km
FROM project.pizza_data
GROUP BY hour_type
ORDER BY avg_delivery_per_km desc;

#Resto which need more capacity
SELECT resto_name, count(*) as total_delivery,
SUM(CASE
	WHEN delay = 'true' THEN 1
    ELSE 0 END) AS delay_delivery, 
round(SUM(CASE
	WHEN delay = 'true' THEN 1
    ELSE 0 END)*100/count(*),2) AS delay_rate
FROM project.pizza_data
GROUP BY resto_name
ORDER BY delay_delivery DESC;

select *
from project.pizza_data;

SHOW FULL TABLES
IN project
where table_type = 'VIEW';

SELECT *
FROM project.vw_pizza_type_delivery_performance_trend;

SELECT
   *
FROM information_schema.tables;

SHOW view;

SELECT TABLE_SCHEMA, TABLE_NAME
FROM information_schema.tables
WHERE TABLE_NAME = 'pizza_data';