SELECT *
FROM project.messy_cafe_records;

#rename column
ALTER TABLE project.messy_cafe_records
RENAME COLUMN `Transaction ID` to `transaction_id`;

ALTER TABLE project.messy_cafe_records
RENAME COLUMN `Price Per Unit` to `price_per_unit`;

ALTER TABLE project.messy_cafe_records
RENAME COLUMN `Total Spent` to `total_spent`;

ALTER TABLE project.messy_cafe_records
RENAME COLUMN `Payment Method` to `payment_method`;

ALTER TABLE project.messy_cafe_records
RENAME COLUMN `Transaction Date` to `transaction_date`;

#transaction duplicate screening    
SELECT transaction_id, count(transaction_id) as transaction_total
FROM project.messy_cafe_records
GROUP BY transaction_id
HAVING count(transaction_id) > 1 ;

#removing unwanted data in items
select item
from project.messy_cafe_records
WHERE item not in ('UNKNOWN', 'ERROR') and trim(item) != ''
GROUP BY item;

select item
from project.messy_cafe_records
WHERE item <> 'UNKNOWN' and item <> 'ERROR' and trim(item) != ''
GROUP BY item;

#checking unwanted data on quantity column
SELECT quantity
FROM project.messy_cafe_records
WHERE quantity in ('UNKNOWN', 'ERROR') and trim(quantity) = '';

#checking unwanted data on price column
SELECT price_per_unit
FROM project.messy_cafe_records
WHERE price_per_unit  in ('UNKNOWN','ERROR') OR trim(price_per_unit) = '';

#checking un-identified data in total spent 
SELECT total_spent
FROM PROJECT.messy_cafe_records
WHERE TOTAL_SPENT  in ('ERROR') or trim(total_spent) = '';

#checking un-identified data in payment
SELECT payment_method
from project.messy_cafe_records
where payment_method  in ('UNKNOWN','ERROR') and trim(payment_method) = '';

#location monitoring 
SELECT distinct location
from project.messy_cafe_records
where location not in ('UNKNOWN','ERROR') and trim(location) != '';

#transaction date monitoring
SELECT transaction_date
FROM project.messy_cafe_records
where transaction_date  not in ('UNKNOWN', 'ERROR') and trim(transaction_date) != '';

#checking duplicate data
SELECT *, 
row_number() over(partition by transaction_id, Item, Quantity, price_per_unit, 
total_spent, payment_method, Location, transaction_date) as row_num
FROM project.messy_cafe_records;

with row_table as (
SELECT *, 
row_number() over(partition by transaction_id, Item, Quantity, price_per_unit, 
total_spent, payment_method, Location, transaction_date) as row_num
FROM project.messy_cafe_records)

select *
from row_table
where row_num > 1;

CREATE TEMPORARY TABLE project.row_table as (
SELECT *, 
row_number() over(partition by transaction_id, Item, Quantity, price_per_unit, 
total_spent, payment_method, Location, transaction_date) as row_num
FROM project.messy_cafe_records);

SELECT *
FROM project.row_table;

#set the unknown, error and empty data with null
UPDATE project.messy_cafe_records
SET ITEM = null
WHERE TRIM(ITEM) IN ('UNKNOWN','ERROR','') ;

UPDATE project.messy_cafe_records
SET total_spent = NULL 
WHERE trim(total_spent) in ('UNKNOWN','ERROR','');

UPDATE project.messy_cafe_records
SET payment_method = NULL
WHERE trim(payment_method) in ('UNKNOWN','ERROR','');

UPDATE project.messy_cafe_records
SET location = null
where trim(location) in ('UNKNOWN','ERROR','');

UPDATE project.messy_cafe_records
SET transaction_date = null
WHERE trim(transaction_date) in ('UNKNOWN','ERROR','');

#creating the cleaned data in temporary table    
CREATE TEMPORARY TABLE project.cafe_cleaned
as (SELECT transaction_id, Item, Quantity, price_per_unit, total_spent, 
payment_method, Location, transaction_date
FROM project.messy_cafe_records
WHERE 
	transaction_id IS NOT NULL AND 
	Item IS NOT NULL AND 
	Quantity IS NOT NULL AND 
	price_per_unit IS NOT NULL AND 
	total_spent IS NOT NULL AND
	payment_method IS NOT NULL AND 
	Location IS NOT NULL AND 
	transaction_date IS NOT NULL);

#data cleaned total
select count(*) as data_cleaned
from project.cafe_cleaned;

#null-contained data 
SELECT transaction_id, Item, Quantity, price_per_unit, total_spent, 
payment_method, Location, transaction_date
FROM project.messy_cafe_records
where transaction_id is null or 
Item is null or 
Quantity is null or 
price_per_unit is null or
total_spent is null or 
payment_method is null or 
Location is null or 
transaction_date is null;

#null contained data total
WITH CTE AS (SELECT transaction_id, Item, Quantity, price_per_unit, total_spent, 
payment_method, Location, transaction_date
FROM project.messy_cafe_records
where transaction_id is null or 
Item is null or 
Quantity is null or 
price_per_unit is null or
total_spent is null or 
payment_method is null or 
Location is null or 
transaction_date is null)

SELECT COUNT(*) AS null_data_total
from CTE;

SELECT *
FROM project.messy_cafe_records;