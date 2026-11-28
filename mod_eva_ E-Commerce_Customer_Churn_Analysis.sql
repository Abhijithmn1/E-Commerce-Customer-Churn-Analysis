USE ecomm;
SET SQL_SAFE_UPDATES = 0;

-- Step 1: Data Cleaning (5 Marks)

-- Handling Missing Values and Outliers:

SELECT ROUND(AVG(WarehouseToHome)) INTO @avg_warehouse FROM customer_churn;
SELECT ROUND(AVG(HourSpendOnApp)) INTO @avg_app_hours FROM customer_churn;
SELECT ROUND(AVG(OrderAmountHikeFromlastYear)) INTO @avg_hike FROM customer_churn;
SELECT ROUND(AVG(DaySinceLastOrder)) INTO @avg_days FROM customer_churn;


UPDATE customer_churn SET WarehouseToHome = @avg_warehouse WHERE WarehouseToHome IS NULL;
UPDATE customer_churn SET HourSpendOnApp = @avg_app_hours WHERE HourSpendOnApp IS NULL;
UPDATE customer_churn SET OrderAmountHikeFromlastYear = @avg_hike WHERE OrderAmountHikeFromlastYear IS NULL;
UPDATE customer_churn SET DaySinceLastOrder = @avg_days WHERE DaySinceLastOrder IS NULL;


SELECT Tenure INTO @mode_tenure FROM customer_churn WHERE Tenure IS NOT NULL GROUP BY Tenure ORDER BY COUNT(*) DESC LIMIT 1;
SELECT CouponUsed INTO @mode_coupon FROM customer_churn WHERE CouponUsed IS NOT NULL GROUP BY CouponUsed ORDER BY COUNT(*) DESC LIMIT 1;
SELECT OrderCount INTO @mode_order FROM customer_churn WHERE OrderCount IS NOT NULL GROUP BY OrderCount ORDER BY COUNT(*) DESC LIMIT 1;


UPDATE customer_churn SET Tenure = @mode_tenure WHERE Tenure IS NULL;
UPDATE customer_churn SET CouponUsed = @mode_coupon WHERE CouponUsed IS NULL;
UPDATE customer_churn SET OrderCount = @mode_order WHERE OrderCount IS NULL;


DELETE FROM customer_churn WHERE WarehouseToHome > 100;

-- Dealing with Inconsistencies:


UPDATE customer_churn 
SET PreferredLoginDevice = 'Mobile Phone' 
WHERE PreferredLoginDevice = 'Phone';

UPDATE customer_churn 
SET PreferedOrderCat = 'Mobile Phone' 
WHERE PreferedOrderCat = 'Mobile';


UPDATE customer_churn 
SET PreferredPaymentMode = 'Cash on Delivery' 
WHERE PreferredPaymentMode = 'COD';

UPDATE customer_churn 
SET PreferredPaymentMode = 'Credit Card' 
WHERE PreferredPaymentMode = 'CC';


-- Step 2: Data Transformation: (3 marks)

-- 2.1 Rename Columns

ALTER TABLE customer_churn 
RENAME COLUMN PreferedOrderCat TO PreferredOrderCat,
RENAME COLUMN HourSpendOnApp TO HoursSpentOnApp;

-- 2.2 Create New Columns & Drop Old Columns

ALTER TABLE customer_churn 
ADD COLUMN ComplaintReceived VARCHAR(5),
ADD COLUMN ChurnStatus VARCHAR(10);

UPDATE customer_churn 
SET ComplaintReceived = IF(Complain = 1, 'Yes', 'No'),
    ChurnStatus = IF(Churn = 1, 'Churned', 'Active');

ALTER TABLE customer_churn 
DROP COLUMN Churn,
DROP COLUMN Complain;

-- Step 3: Data Exploration and Analysis: (17 marks)Data Exploration and Analysis: (17 marks)

-- 1. Retrieve the count of churned and active customers from the dataset.
SELECT ChurnStatus, COUNT(*) AS CustomerCount 
FROM customer_churn 
GROUP BY ChurnStatus;

-- 2. Display the average tenure and total cashback amount of customers who churned.
SELECT ROUND(AVG(Tenure), 2) AS AvgTenure, SUM(CashbackAmount) AS TotalCashback 
FROM customer_churn 
WHERE ChurnStatus = 'Churned';

-- 3. Determine the percentage of churned customers who complained.
SELECT ROUND((SUM(CASE WHEN ComplaintReceived = 'Yes' THEN 1 ELSE 0 END) / COUNT(*)) * 100, 2) AS ComplainedPercentage 
FROM customer_churn 
WHERE ChurnStatus = 'Churned';

-- 4. Identify the city tier with the highest number of churned customers whose preferred order category is Laptop & Accessory.
SELECT CityTier, COUNT(*) AS ChurnedCount 
FROM customer_churn 
WHERE ChurnStatus = 'Churned' AND PreferredOrderCat = 'Laptop & Accessory' 
GROUP BY CityTier 
ORDER BY ChurnedCount DESC 
LIMIT 1;

-- 5. Identify the most preferred payment mode among active customers.
SELECT PreferredPaymentMode, COUNT(*) AS UsageCount 
FROM customer_churn 
WHERE ChurnStatus = 'Active' 
GROUP BY PreferredPaymentMode 
ORDER BY UsageCount DESC 
LIMIT 1;

-- 6. Total order amount hike from last year for single customers who prefer mobile phones for ordering
SELECT SUM(OrderAmountHikeFromlastYear) AS TotalOrderAmountHike 
FROM customer_churn 
WHERE MaritalStatus = 'Single' AND PreferredOrderCat = 'Mobile Phone';

-- 7. Average number of devices registered among customers who used UPI as their preferred payment mode
SELECT ROUND(AVG(NumberOfDeviceRegistered), 2) AS AvgDevicesRegistered 
FROM customer_churn 
WHERE PreferredPaymentMode = 'UPI';

-- 8. City tier with the highest number of customers
SELECT CityTier, COUNT(*) AS TotalCustomers 
FROM customer_churn 
GROUP BY CityTier 
ORDER BY TotalCustomers DESC 
LIMIT 1;

-- 9. Gender that utilized the highest number of coupons
SELECT Gender, SUM(CouponUsed) AS TotalCouponsUsed 
FROM customer_churn 
GROUP BY Gender 
ORDER BY TotalCouponsUsed DESC 
LIMIT 1;

-- 10. Number of customers and maximum hours spent on the app in each preferred order category
SELECT PreferredOrderCat, COUNT(*) AS CustomerCount, MAX(HoursSpentOnApp) AS MaxHoursSpent 
FROM customer_churn 
GROUP BY PreferredOrderCat;

-- 11. Total order count for customers who prefer credit cards and have the maximum satisfaction score
SELECT SUM(OrderCount) AS TotalOrderCount 
FROM customer_churn 
WHERE PreferredPaymentMode = 'Credit Card' 
  AND SatisfactionScore = (SELECT MAX(SatisfactionScore) FROM customer_churn);

-- 12. Average satisfaction score of customers who have complained
SELECT ROUND(AVG(SatisfactionScore), 2) AS AvgSatisfactionScore 
FROM customer_churn 
WHERE ComplaintReceived = 'Yes';

-- 13. Preferred order category among customers who used more than 5 coupons
SELECT PreferredOrderCat, COUNT(*) AS CustomerCount 
FROM customer_churn 
WHERE CouponUsed > 5 
GROUP BY PreferredOrderCat 
ORDER BY CustomerCount DESC;

-- 14. Top 3 preferred order categories with the highest average cashback amount
SELECT PreferredOrderCat, ROUND(AVG(CashbackAmount), 2) AS AvgCashback 
FROM customer_churn 
GROUP BY PreferredOrderCat 
ORDER BY AvgCashback DESC 
LIMIT 3;

-- 15. Preferred payment modes of customers whose average tenure is 10 months and have placed more than 500 orders
SELECT PreferredPaymentMode, ROUND(AVG(Tenure), 2) AS AvgTenure, SUM(OrderCount) AS TotalOrders 
FROM customer_churn 
GROUP BY PreferredPaymentMode 
HAVING ROUND(AVG(Tenure)) = 10 AND SUM(OrderCount) > 500;

-- 16. Categorize customers by WarehouseToHome distance and display churn status breakdown
SELECT 
    CASE 
        WHEN WarehouseToHome <= 5 THEN 'Very Close Distance'
        WHEN WarehouseToHome <= 10 THEN 'Close Distance'
        WHEN WarehouseToHome <= 15 THEN 'Moderate Distance'
        ELSE 'Far Distance'
    END AS DistanceCategory,
    ChurnStatus,
    COUNT(*) AS CustomerCount
FROM customer_churn
GROUP BY DistanceCategory, ChurnStatus
ORDER BY FIELD(DistanceCategory, 'Very Close Distance', 'Close Distance', 'Moderate Distance', 'Far Distance'), ChurnStatus;

-- 17. Order details of married customers in City Tier-1 with order counts above the overall average
SELECT CustomerID, MaritalStatus, CityTier, PreferredOrderCat, OrderCount, OrderAmountHikeFromlastYear, CouponUsed, DaySinceLastOrder, CashbackAmount 
FROM customer_churn 
WHERE MaritalStatus = 'Married' 
  AND CityTier = 1 
  AND OrderCount > (SELECT AVG(OrderCount) FROM customer_churn);
  
  
  -- Step 4: Step 4: Customer Returns Table & Join Query
  
  CREATE TABLE customer_returns (
    ReturnID INT PRIMARY KEY,
    CustomerID INT,
    ReturnDate DATE,
    RefundAmount INT,
    FOREIGN KEY (CustomerID) REFERENCES customer_churn(CustomerID)
);

INSERT INTO customer_returns (ReturnID, CustomerID, ReturnDate, RefundAmount) VALUES
(1001, 50022, '2023-01-01', 2130),
(1002, 50316, '2023-01-23', 2000),
(1003, 51099, '2023-02-14', 2290),
(1004, 52321, '2023-03-08', 2510),
(1005, 52928, '2023-03-20', 3000),
(1006, 53749, '2023-04-17', 1740),
(1007, 54206, '2023-04-21', 3250),
(1008, 54838, '2023-04-30', 1990);

SELECT 
    r.ReturnID,
    r.ReturnDate,
    r.RefundAmount,
    c.*
FROM customer_returns r
INNER JOIN customer_churn c ON r.CustomerID = c.CustomerID
WHERE c.ChurnStatus = 'Churned' 
  AND c.ComplaintReceived = 'Yes';