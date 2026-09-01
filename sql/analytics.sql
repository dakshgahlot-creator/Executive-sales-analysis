-- Executive Sales Dashboard
-- SQL Business Analysis
-- Dataset: Superstore

-- =====================================================
-- EXECUTIVE SALES DASHBOARD
-- SQL BUSINESS ANALYSIS
-- Dataset: Superstore
-- BigQuery Table:
-- named-container-507206-a3.sales_analysis.superstore
-- =====================================================


-- =====================================================
-- CEO QUESTION 1: OVERALL BUSINESS PERFORMANCE
--
-- Business Objective:
-- Provide a high-level snapshot of company performance.
-- =====================================================

-- Query 1: Overall KPIs
-- Metrics:
-- Total Sales
-- Total Profit
-- Total Quantity
-- Total Orders
-- Profit Margin

SELECT
    ROUND(SUM(sales),2) AS Total_Sales,
    ROUND(SUM(profit),2) AS Total_Profit,
    ROUND(SUM(Quantity),2) AS Total_Quantity,
    COUNT(DISTINCT(`Order ID`)) AS Total_Orders,
    ROUND((SUM(profit)/SUM(sales)*100),2) AS Profit_Margin
FROM `named-container-507206-a3.sales_analysis.superstore`;


-- =====================================================
-- CEO QUESTION 2: SALES & PROFIT TRENDS
--
-- Business Objective:
-- Understand how sales and profitability have changed
-- over time and identify important trends.
-- =====================================================

-- Query 2: Yearly Sales & Profit

SELECT 
    EXTRACT(Year from `Order Date`) AS Year,
    ROUND(SUM(Sales),2) AS Sales,
    ROUND(SUM(profit),2) AS Profit
FROM `named-container-507206-a3.sales_analysis.superstore`
GROUP BY Year
ORDER BY Year;


-- Query 3: Monthly Sales & Profit

SELECT
    EXTRACT(Year from `Order Date`) AS Year,
    EXTRACT(Month from `Order Date`) AS Month,
    ROUND(SUM(Sales),2) AS Sales,
    ROUND(SUM(profit),2) AS Profit
FROM `named-container-507206-a3.sales_analysis.superstore`
GROUP BY Year, Month
ORDER BY Year, Month;


-- =====================================================
-- CEO QUESTION 3: REGIONAL PERFORMANCE
--
-- Business Objective:
-- Identify the regions and states driving revenue
-- and profitability.
-- =====================================================

-- Query 4: Performance by Region

SELECT 
  Region,
  ROUND(SUM(Sales),2) AS Total_Sales,
  ROUND(SUM(Profit),2) AS Total_Profit
FROM `named-container-507206-a3.sales_analysis.superstore`
GROUP BY Region
ORDER BY Total_Sales desc;


-- Query 5: Performance by State

SELECT 
  State_Province,
  ROUND(SUM(Sales),2) AS Total_Sales,
  ROUND(SUM(Profit),2) AS Total_Profit
FROM `named-container-507206-a3.sales_analysis.superstore`
GROUP BY State_Province
ORDER BY Total_Sales desc;


-- =====================================================
-- CEO QUESTION 4: PRODUCT PERFORMANCE
--
-- Business Objective:
-- Identify profitable and loss-making product categories,
-- sub-categories and products.
-- =====================================================

-- Query 6: Category & Sub-Category Performance

SELECT 
  Category,
  `Sub-Category`, 
  ROUND(SUM(PROFIT),0) as Total_Profit,
  CASE 
      WHEN SUM(Profit)>0 THEN 'Profit Making'
      WHEN SUM(Profit)<0 THEN 'Loss Making'
      ELSE 'No Profit, No Loss'
    END AS Profit_Loss_Status
  
FROM `named-container-507206-a3.sales_analysis.superstore`
GROUP BY Category, `Sub-Category`
ORDER BY Category, Total_Profit DESC;



-- Query 7: Top Products

WITH aggregation as( 
SELECT
  `Product Name`,
  ROUND(SUM(sales),0) AS Total_Sales,
  ROUND(SUM(Profit),0) AS Total_Profit
 FROM `named-container-507206-a3.sales_analysis.superstore`
GROUP BY `Product name`
)

SELECT *,   
  DENSE_RANK() OVER(ORDER BY Total_Profit DESC) AS Top_Rank
  
FROM aggregation
QUALIFY Top_rank <= 10;

-- Query 8: Bottom Products

WITH aggregation AS( 
SELECT
  `Product Name`,
  ROUND(SUM(sales),0) AS Total_Sales,
  ROUND(SUM(Profit),0) AS Total_Profit
 FROM `named-container-507206-a3.sales_analysis.superstore`
GROUP BY `Product name`
)


SELECT *,   
  DENSE_RANK() OVER(ORDER BY Total_Profit ASC) AS Bottom_Rank
  
FROM aggregation
QUALIFY Bottom_Rank <= 10;



-- =====================================================
-- CEO QUESTION 5: CUSTOMER PERFORMANCE
--
-- Business Objective:
-- Identify high-value customers and understand
-- customer profitability.
-- =====================================================

-- Query 9: Top Customers by Sales

SELECT 
  `Customer ID`,
  `Customer Name`,
  ROUND(SUM(sales),2) AS Total_Amount_Spent
FROM `named-container-507206-a3.sales_analysis.superstore`
GROUP BY `Customer ID`, `Customer Name`
ORDER BY Total_Amount_Spent DESC
LIMIT 1;



-- Query 10: Top Customers by Profit

SELECT 
  `Customer ID`,
  `Customer Name`,
  ROUND(SUM(profit),2) AS Total_Profit_Generated
FROM `named-container-507206-a3.sales_analysis.superstore`
GROUP BY `Customer ID`, `Customer Name`
ORDER BY Total_Profit_Generated DESC
LIMIT 1;


-- =====================================================
-- CEO QUESTION 6: DISCOUNT & PROFITABILITY
--
-- Business Objective:
-- Understand whether higher discounts are associated
-- with lower profitability.
-- =====================================================

-- Query 11: Discount vs Profit

SELECT
  Discount,
  COUNT(*) AS Orders,
  ROUND(SUM(Sales), 0) AS Total_Sales,
  ROUND(SUM(Profit), 0) AS Total_Profit,
  ROUND(AVG(Profit), 2) AS Avg_Profit
FROM `named-container-507206-a3.sales_analysis.superstore`
GROUP BY Discount
ORDER BY Discount;

-- =====================================================
-- CEO QUESTION 7: SHIPPING PERFORMANCE
--
-- Business Objective:
-- Understand shipping patterns and their relationship
-- with business performance.
-- =====================================================

-- Query 12: Shipping Performance

SELECT 
  `Ship Mode`,
  COUNT(DISTINCT(`Order ID`)) AS Total_Orders, 
  ROUND(AVG(DATE_DIFF(`Ship Date`,`Order Date`, Day)),2) AS Average_Shipping_Days
FROM `named-container-507206-a3.sales_analysis.superstore`
GROUP BY `Ship Mode`
ORDER BY Average_Shipping_Days;