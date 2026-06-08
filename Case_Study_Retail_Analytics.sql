create database retail_analytics;

/*Problem statement1:-
Write a query to identify the number of duplicates in "sales_transaction" table. Also, create
a separate table containing the unique values and remove the the original table from the 
databases and replace the name of the new table with the original name.
Hint:
Use the “Sales_transaction” table.
There will be two resulting tables in the output. First, the table where the count of 
duplicates will be identified and in the second table we can check if the duplicates were 
removed or not by selecting the whole table.*/

# Solution 1:-
Select TransactionID,Count(*) From sales_transaction
Group by TransactionID having Count(*) > 1;

CREATE TABLE Sales_transaction_unique AS
SELECT DISTINCT * FROM
Sales_transaction;

DROP TABLE Sales_transaction;

ALTER TABLE Sales_transaction_unique RENAME TO Sales_transaction;

SELECT * FROM Sales_transaction; 

/*Problem statement 2:-
Write a query to identify the discrepancies in the price of the same product in 
"sales_transaction" and "product_inventory" tables. Also, update those discrepancies to 
match the price in both the tables.
Hint:
Use the "sales_transaction" and the "product_inventory" tables.There will be two resulting 
tables in the output. First, the table where the discrepancies will be identified and in the
second table we can check if the discrepancies were updated or not.*/

# Solution 2:-
Select st.TransactionID, st.Price as TransactionPrice,pin.Price as InventoryPrice  
From sales_transaction st 
Join product_inventory pin 
On pin.ProductID = st.ProductID
Where st.Price <> pin.Price;

Update sales_transaction st 
Join product_inventory pin 
On pin.ProductID = st.ProductID
Set st.Price = pin.Price
Where st.Price <> pin.Price;

Select *from sales_transaction;

/*Problem statement 3:-
Write a SQL query to identify the null values in the dataset and replace those by “Unknown”.
Hint:
Use the customer_profiles table.Identify the columns which contains null values and count 
the number of cells containing null values. Update those values with “unknown” and showcase 
the changes that the query has created.*/

# Solution 3:-
-- Step 1: Count the number of NULLs in 'Location'
SELECT COUNT(*) FROM Customer_Profiles
WHERE Age IS NULL OR Gender IS NULL OR Location IS NULL;

-- Step 2 . Update NULLs with 'Unknown'
UPDATE customer_profiles
SET Location = 'Unknown'
WHERE Location IS NULL;

-- Step 3 : Display updated customer_profiles
SELECT CustomerID, Age, Gender, Location, JoinDate FROM customer_profiles;

/*Problem statement 4:-
Write a SQL query to clean the DATE column in the dataset.
Steps:
Create a separate table and change the data type of the date column as it is in TEXT format 
and name it as you wish to.
Remove the original table from the database.
Change the name of the new table and replace it with the original name of the table.
Hint:
Use the “Sales_transaction” tables.
The resulting table will display a separate column named TransactionDate_updated.*/

# Solution 4:-
CREATE TABLE Sales_transaction_new AS
SELECT TransactionID,CustomerID,ProductID,QuantityPurchased,TransactionDate,Price,
DATE(TransactionDate) AS TransactionDate_updated
-- CAST(TransactionDate AS DATE) AS TransactionDate_updated
-- 2nd method by using the CAST function
FROM Sales_transaction;

DROP TABLE Sales_transaction;

RENAME TABLE Sales_transaction_new TO Sales_transaction;

SELECT * FROM Sales_transaction;

/*Problem statement:-5
Write a SQL query to summarize the total sales and quantities sold per product by the 
company.
(Here, the data has been already cleaned in the previous steps and from here we will be 
understanding the different types of data analysis from the given dataset.)
Hint:
Use the “Sales_transaction” table.
The resulting table will display the total quantity purchased by the customers and the 
total sales done by the company to evaluate the product performance.
Return the result table in descending order corresponding to Total Sales Column.*/

# Solution 5:-
Select ProductID,SUM(QuantityPurchased) as TotalUnitsSold,SUM(QuantityPurchased*Price)
as TotalSales From Sales_transaction 
Group By ProductID Order By TotalSales Desc;

/*Problem statement 6:-
Write a SQL query to count the number of transactions per customer to understand purchase 
frequency.
Hint:
Use the “Sales_transaction” table.
The resulting table will be counting the number of transactions corresponding to each 
customerID.
Return the result table ordered by NumberOfTransactions in descending order.*/

# Solution 6:-
Select CustomerID,Count(*) as NumberOfTransactions From Sales_transaction 
Group by CustomerID order by NumberOfTransactions Desc;

/*Problem statement 7:-
Write a SQL query to evaluate the performance of the product categories based on the total 
sales which help us understand the product categories which needs to be promoted in the 
marketing campaigns.
Hint:
Use the “Sales_transaction” and "product_inventory" table.
The resulting table must display product categories, the aggregated count of units sold 
for each category, and the total sales value per category.
Return the result table ordering by TotalSales in descending order.*/

# Solution 7:-
Select p.Category,Sum(s.QuantityPurchased) as TotalUnitsSold,Sum(s.QuantityPurchased*s.Price)
As TotalSales From Sales_transaction s 
Join product_inventory p on s.ProductID=p.ProductID
Group By p.Category order by TotalSales Desc;

/*Problem statement 8:-
Write a SQL query to find the top 10 products with the highest total sales revenue from the 
sales transactions. This will help the company to identify the High sales products which 
needs to be focused to increase the revenue of the company.
Hint:
Use the “Sales_transaction” table.
The resulting table should be limited to 10 productIDs whose TotalRevenue 
(Product of Price and QuantityPurchased) is the highest.
Return the result table ordering by TotalRevenue in descending order.*/

# Solution 8:-
Select ProductID,Sum(QuantityPurchased*Price) as TotalRevenue From sales_transaction 
Group by ProductID Order By TotalRevenue Desc Limit 10;

/*Problem statement 9:-
Write a SQL query to find the ten products with the least amount of units sold from the sales
transactions, provided that at least one unit was sold for those products.
Hint:
Use the “Sales_transaction” table.
The resulting table should be limited to 10 productIDs whose TotalUnitsSold 
(sum of QuantityPurchased) is the least. (The limit value can be adjusted accordingly)
Return the result table ordering by TotalUnitsSold in ascending order.*/

# Solution 9:-
Select ProductID,Sum(QuantityPurchased) as TotalUnitsSold From sales_transaction 
Group By ProductID Having TotalUnitsSold >0 Order By TotalUnitsSold Asc Limit 10;

/*Problem statement 10:-
Write a SQL query to identify the sales trend to understand the revenue pattern of the 
company.
Hint:
Use the “sales_transaction” table.
The resulting table must have DATETRANS in date format, count the number of transaction on 
that particular date, total units sold and the total sales took place.
Return the result table ordered by datetrans in descending order.*/

# Solution 10:-
alter table sales_transaction
modify TransactionDate DATE;
select TransactionDate as DATETRANS, count(*) as Transaction_count,
sum(QuantityPurchased) as TotalUnitsSold, Round(sum(Price*QuantityPurchased),2) as TotalSales
from sales_transaction group by DATETRANS order by DATETRANS desc;

/*Problem statement 11:-
Write a SQL query to understand the month on month growth rate of sales of the company which
will help understand the growth trend of the company.
Hint:
Use the “sales_transaction” table.
The resulting table must extract the month from the transactiondate and then the Month on 
month growth percentange should be calculated. 
(Total sales present month - total sales previous month/ total sales previous month * 100)
Round all numerical answers to 2 decimal places
Return the result table ordering by month.*/

# Solution 11:-
WITH monthly_sales AS (
SELECT EXTRACT(MONTH FROM TransactionDate) AS month,
ROUND(SUM(QuantityPurchased * Price), 2) AS total_sales 
FROM sales_transaction GROUP BY month
)

SELECT month,total_sales,
Round(LAG(total_sales) OVER (ORDER BY month),2) AS previous_month_sales,
ROUND(((total_sales - LAG(total_sales) OVER (ORDER BY month)) / 
NULLIF(LAG(total_sales) OVER (ORDER BY month), 0)) * 100, 2) AS mom_growth_percentage
FROM monthly_sales ORDER BY month;

/*Problem statement 12:-
Write a SQL query that describes the number of transaction along with the total amount spent
by each customer which are on the higher side and will help us understand the customers who 
are the high frequency purchase customers in the company.
Hint:
Use the “sales_transaction” table.
The resulting table must have number of transactions more than 10 and TotalSpent more than 
1000 on those transactions by the corresponding customers.
Return the result table on the “TotalSpent” in descending order.*/

# Solution 12:-
Select CustomerID,Count(*) As NumberOfTransactions,Sum(QuantityPurchased*Price) as TotalSpent 
From sales_transaction Group by CustomerID Having NumberOfTransactions>10 and TotalSpent>1000
Order by TotalSpent DESC ;

/*Problem statement 13:-
Write a SQL query that describes the number of transaction along with the total amount spent 
by each customer, which will help us understand the customers who are occasional customers 
or have low purchase frequency in the company.
Hint:
Use the “Sales_transaction” table.
The resulting table must have number of transactions less than or equal to 2 and 
corresponding total amount spent on those transactions by related customers.
Return the result table of “NumberOfTransactions” in ascending order and “TotalSpent” 
in descending order.*/

# Solution 13:-
Select CustomerID,Count(*) as NumberOfTransactions,Sum(QuantityPurchased*Price) as TotalSpent 
From Sales_transaction Group by CustomerID Having NumberOfTransactions<=2 
Order by NumberOfTransactions Asc,TotalSpent Desc ;

/*Problem statement 14:-
Write a SQL query that describes the total number of purchases made by each customer against 
each productID to understand the repeat customers in the company.
Hint:
Use the “Sales_transaction” table.
The resulting table must have "CustomerID", "ProductID" and the number of times that 
particular customer have purchases the product.
The number of times the customer has purchased should be more than once.
Return the result table in descending order corresponding to the TimesPurchased column.*/

# Solution 14:-
Select CustomerID,ProductID,Sum(QuantityPurchased) as TimesPurchased From Sales_transaction
Group by CustomerID,ProductID Having TimesPurchased>1 Order by TimesPurchased Desc;

/*Problem statement 15:-
Write a SQL query that describes the duration between the first and the last purchase of the 
customer in that particular company to understand the loyalty of the customer.
Hints:
Use the "Sales_transaction" table.
The DATE column will be majorly in use in the question and the TransactionDate column in 
Sales_transaction is in text format. 
Thus, the format of the TransactionDate column should be changed.
The resulting table must have the first date of purchase, the last date of purchase and the 
difference between the first and the last date of purchase.
The difference between the first and the last date of purchase should be more than 0.
Return the table in descending order corresponding to DaysBetweenPurchases.*/

# Solution 15:-
select CustomerID,
min(str_to_date(transactiondate ,'%Y-%m-%d')) as FirstPurchase,
max(str_to_date(transactiondate, '%Y-%m-%d')) as LastPurchase,
datediff(max(str_to_date(transactiondate ,'%Y-%m-%d')),
min(str_to_date(transactiondate ,'%Y-%m-%d'))) as DaysBetweenPurchases from sales_transaction
group by customerid having DaysBetweenPurchases > 0
order by DaysBetweenPurchases desc;

/*Problem statement 16:-
Write an SQL query that segments customers based on the total quantity of products they have 
purchased. Also, count the number of customers in each segment which will help us target a 
particular segment for marketing.
Hint:
Use the customer_profiles and sales_transaction tables.
Create a separate table named customer_segment and create the segments on the total quantity 
of the purchased products.
To segment customers based on their purchasing behavior for targeted marketing campaigns.
Create Customer segments on the following criteria-
The resulting table should count the number of customers in different customer segments.
Return the result table in any order.*/

# Solution 16:-
with customer_segment  as ( select cp.CustomerID,
case when sum(st.QuantityPurchased) between 1 and 10 then 'Low'
when sum(st.QuantityPurchased) between 11 and 30 then 'Med'
else 'High' end as CustomerSegment from  sales_transaction st 
join customer_profiles cp 
on st.CustomerID=cp.CustomerID
group by 1
)
select CustomerSegment,count(*)
from customer_segment
group by 1;




















































