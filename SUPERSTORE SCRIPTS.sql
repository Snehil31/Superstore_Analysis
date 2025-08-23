USE project_data;							-- Activating the Schema --

SELECT * FROM superstore;					-- Viewing the Superstore Data --

SELECT COUNT(*) FROM superstore;			-- Counting the number of Rows present in Superstore Data --

DESC superstore;							-- Describing the Superstore Data --

-------------------------- RENAMING THE COLUMNS -----------------------

ALTER TABLE superstore
	CHANGE COLUMN `Row ID` `Row_ID` INT PRIMARY KEY NOT NULL,
	CHANGE COLUMN `Order ID` `Order_ID` VARCHAR(30),
	CHANGE COLUMN `Order Date` `Order_Date` TEXT,
	CHANGE COLUMN `Ship Date` `Ship_Date` TEXT,
	CHANGE COLUMN `Ship Mode` `Ship_Mode` TEXT,
	CHANGE COLUMN `Customer ID` `Customer_ID` TEXT,
	CHANGE COLUMN `Customer Name` `Customer_Name` TEXT,
	CHANGE COLUMN `Postal Code` `Postal_Code` INT,
	CHANGE COLUMN `Product ID` `Product_ID` TEXT,
	CHANGE COLUMN `Sub-Category` `Sub_Category` TEXT,
	CHANGE COLUMN `Product Name` `Product_Name` TEXT;
    
-------------------------- END RENAMING THE COLUMNS -----------------------


-------------------------- MODIFYING THE DATE COLUMNS (ORDER_DATE, SHIP_DATE) -----------------------

SELECT * FROM superstore;


SELECT
	ORDER_DATE,
    SHIP_DATE
FROM superstore;


SELECT
	ORDER_DATE
FROM superstore
WHERE ORDER_DATE LIKE '%/%';


SELECT
	ORDER_DATE,
    DATE_FORMAT(STR_TO_DATE(REPLACE(ORDER_DATE,'/','-'), '%m-%d-%Y'), '%m-%d-%Y') AS O_DATE
FROM superstore
WHERE ORDER_DATE LIKE '%/%';


SELECT
    SHIP_DATE,
    DATE_FORMAT(STR_TO_DATE(REPLACE(SHIP_DATE,'/','-'), '%m-%d-%Y'), '%m-%d-%Y') AS S_DATE
FROM superstore
WHERE SHIP_DATE LIKE '%/%';


CREATE TABLE superstore_nodub AS
SELECT * FROM superstore;


UPDATE superstore_nodub
SET ORDER_DATE = DATE_FORMAT(STR_TO_DATE(REPLACE(ORDER_DATE,'/','-'), '%m-%d-%Y'), '%m-%d-%Y')
WHERE ORDER_DATE LIKE '%/%';


UPDATE superstore_nodub
SET SHIP_DATE = DATE_FORMAT(STR_TO_DATE(REPLACE(SHIP_DATE,'/','-'), '%m-%d-%Y'), '%m-%d-%Y')
WHERE SHIP_DATE LIKE '%/%';


SELECT * FROM superstore;


SELECT * FROM superstore_nodub;


DROP TABLE superstore;


ALTER TABLE superstore_nodub
RENAME TO superstore;

----------------------- END OF MODIFICATION OF DATE COLUMNS (ORDER_DATE, SHIP_DATE) --------------------


-------------------------- CHECKING FOR DUPLICATES -----------------------

SELECT * FROM superstore;

SELECT ROW_ID, COUNT(*) FROM superstore GROUP BY ROW_ID HAVING COUNT(*) > 1;

SELECT Order_ID, COUNT(*) FROM superstore GROUP BY Order_ID HAVING COUNT(*) > 1;

SELECT Customer_ID, COUNT(*) FROM superstore GROUP BY Customer_ID HAVING COUNT(*) > 1;

-------------------------- END OF CHECKING FOR DUPLICATES -----------------------


-------------------------- CREATING COLUMN FOR MONTH AND YEAR -----------------------

SELECT * FROM superstore;


ALTER TABLE superstore
ADD COLUMN Order_Month VARCHAR(20),
ADD COLUMN Order_Mon_Year VARCHAR(20),
ADD COLUMN Order_Date_Mod DATE;


SELECT
	ORDER_DATE,
    MONTHNAME(STR_TO_DATE(ORDER_DATE, '%m-%d-%Y')) AS Order_Month,
    DATE_FORMAT(STR_TO_DATE(ORDER_DATE, '%m-%d-%Y'), '%M-%Y') AS Order_Mon_Year,
    DATE(DATE_FORMAT(STR_TO_DATE(ORDER_DATE, '%m-%d-%Y'), '%Y-%m-%d')) AS Order_Date_Mod
FROM superstore;


UPDATE superstore
SET Order_Month = MONTH(STR_TO_DATE(ORDER_DATE, '%m-%d-%Y')),
Order_Mon_Year = DATE_FORMAT(STR_TO_DATE(ORDER_DATE, '%m-%d-%Y'), '%M-%Y'),
Order_Date_Mod = DATE(DATE_FORMAT(STR_TO_DATE(ORDER_DATE, '%m-%d-%Y'), '%Y-%m-%d'));


SELECT
	ORDER_DATE,
    Order_Month,
    Order_Mon_Year,
    Order_Date_Mod
FROM superstore;

-------------------------- END OF CREATING COLUMN FOR MONTH AND YEAR -----------------------


----------------------------- EDA -----------------------------

SELECT * FROM superstore;


-- Calculating Total_Orders based on Ship Mode --

SELECT
	Ship_Mode,
    COUNT(*) AS Order_Counts
FROM superstore
GROUP BY Ship_Mode
ORDER BY Order_Counts DESC;


-- Calculating Total_Orders and Total_Sales based on Segment --

SELECT
	Segment,
    COUNT(*) AS Order_Counts,
    ROUND(SUM(Sales), 2) AS Total_Sales
FROM superstore
GROUP BY Segment
ORDER BY Total_Sales DESC;


-- Calculating Total_Orders, Avg_Quantity_Sold, Total_Profit and Total_Sales based on Region --

SELECT
	Region,
    COUNT(*) AS Order_Counts,
    ROUND(AVG(Quantity), 2) AS Avg_Qunatity_Sold,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    ROUND(SUM(Sales), 2) AS Total_Sales
FROM superstore
GROUP BY Region
ORDER BY Total_Sales DESC;


-- Calculating Total_Orders, Avg_Quantity_Sold, Total_Profit and Total_Sales based on Region and City --

SELECT
	Region,
    City,
    COUNT(*) AS Order_Counts,
    ROUND(AVG(Quantity), 2) AS Avg_Qunatity_Sold,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    ROUND(SUM(Sales), 2) AS Total_Sales
FROM superstore
GROUP BY Region, City
ORDER BY Region, Total_Sales DESC;


-- Calculating Total_Orders, Avg_Quantity_Sold, Total_Profit and Total_Sales based on Region and Category --

SELECT
	Region,
    Category,
    COUNT(*) AS Order_Counts,
    ROUND(AVG(Quantity), 2) AS Avg_Qunatity_Sold,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    ROUND(SUM(Sales), 2) AS Total_Sales
FROM superstore
GROUP BY Category, Region
ORDER BY Region, Total_Sales DESC;


-- Calculating Total_Orders, Avg_Quantity_Sold, Total_Profit and Total_Sales based on Category and Sub-Category --

SELECT
	Category,
    Sub_Category,
    COUNT(*) AS Order_Counts,
    ROUND(AVG(Quantity), 2) AS Avg_Qunatity_Sold,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    ROUND(SUM(Sales), 2) AS Total_Sales
FROM superstore
GROUP BY Category, Sub_Category
ORDER BY Category, Total_Sales DESC;


----------------------------- CTE (Common Table Expression) Start -----------------------------

WITH qty_change AS (
	SELECT
		YEAR(Order_Date_Mod) AS Years,
		SUM(Quantity) AS Total_Quantity,
        SUM(Sales) AS Total_Sales
	FROM superstore
    GROUP BY YEAR(Order_Date_Mod)
    ORDER BY YEAR(Order_Date_Mod) ASC
)

-- Calculating Yearly Sales and Quantity Sold along with % change as compared to previous values --

SELECT
	Years,
    Total_Quantity,
    ROUND(((Total_Quantity - LAG(Total_Quantity) OVER ()) * 100) / LAG(Total_Quantity) OVER (), 2) AS Qty_Percent_Change,
    ROUND(Total_Sales, 2) AS Total_Sale,
    ROUND(((Total_Sales - LAG(Total_Sales) OVER ()) * 100) / LAG(Total_Sales) OVER (), 2) AS Sales_Percent_Change
FROM qty_change;

----------------------------- CTE (Common Table Expression) End -----------------------------


----------------------------- Windows Function for Monthly Sales Start -----------------------------

SELECT
	DISTINCT Order_Mon_Year,
    ROUND(SUM(Sales) OVER (PARTITION BY YEAR(Order_Date_Mod), MONTH(Order_Date_Mod) ORDER BY Order_Mon_Year ASC), 2) AS Total_Sales
FROM superstore;

----------------------------- Windows Function End -----------------------------


-------------------------------------------- EDA End -------------------------------------------------


----------------------------- Creating Views for Outperforming Sub-Categories, States and Cities by Years Start -----------------------------

-- Views for Top 3 Sub-Categories over the Years Start --

CREATE VIEW Top_Performing_Sub_Categories_By_Years AS
WITH Top_Sub_Category AS (
SELECT
	Sub_Category,
    YEAR(Order_Date_Mod) AS Years,
    SUM(Sales) AS Total_Sales,
    RANK() OVER (PARTITION BY YEAR(Order_Date_Mod) ORDER BY SUM(Sales) DESC) AS Top_3_Performers
FROM superstore
GROUP BY Years, Sub_Category
)

SELECT
	Years,
	Sub_Category
FROM Top_Sub_Category
WHERE Top_3_Performers IN (1,2,3);

-- Views for Top 3 Sub-Categories over the Years End --


-- Views for Top 3 States over the Years Start --

CREATE VIEW Top_Performing_States_By_Years AS
WITH Top_States AS (
SELECT
	State,
    YEAR(Order_Date_Mod) AS Years,
    SUM(Sales) AS Total_Sales,
    RANK() OVER (PARTITION BY YEAR(Order_Date_Mod) ORDER BY SUM(Sales) DESC) AS Top_3_Performers
FROM superstore
GROUP BY Years, State
)

SELECT
	Years,
	State
FROM Top_States
WHERE Top_3_Performers IN (1,2,3);

-- Views for Top 3 States over the Years End --


-- Views for Top 3 Cities over the Years Start --

CREATE VIEW Top_Performing_Cities_By_Years AS
WITH Top_Cities AS (
SELECT
	City,
    YEAR(Order_Date_Mod) AS Years,
    SUM(Sales) AS Total_Sales,
    RANK() OVER (PARTITION BY YEAR(Order_Date_Mod) ORDER BY SUM(Sales) DESC) AS Top_3_Performers
FROM superstore
GROUP BY Years, City
)

SELECT
	Years,
	City
FROM Top_Cities
WHERE Top_3_Performers IN (1,2,3);

-- Views for Top 3 Cities over the Years End --


SELECT * FROM Top_Performing_Sub_Categories_By_Years;
SELECT * FROM Top_Performing_States_By_Years;
SELECT * FROM Top_Performing_Cities_By_Years;

----------------------------- Creating Views for Outperforming Sub-Categories, States and Cities by Years End -----------------------------