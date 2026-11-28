E-Commerce Customer Churn Analysis — Step-by-Step Procedure

1. Environment and Database Setup

Open MySQL Workbench and connect to your local MySQL server instance.

Open the database setup script file from the File menu.

Execute the entire script to create the e-commerce database and populate the customer churn table.

Refresh the Schemas panel in the navigator to confirm that the new database appears.

Open a new SQL query tab, select the e-commerce database as the active schema, and disable safe update mode so that bulk updates and deletions can run without primary key restrictions.

2. Data Cleaning

Mean Imputation:

Calculate the average values rounded to the nearest integer for the warehouse-to-home distance, hours spent on the app, order amount hike from last year, and days since last order columns.

Update all missing records in those four columns with their respective rounded averages.

Mode Imputation:

Identify the most frequently occurring value for the tenure, coupons used, and order count columns.

Update all missing records in those three columns with their respective most frequent values.

Outlier Removal:

Remove all customer records where the warehouse-to-home distance exceeds 100 kilometers.

Data Standardization:

Standardize login device values by replacing "Phone" with "Mobile Phone".

Standardize preferred order category values by replacing "Mobile" with "Mobile Phone".

Standardize payment mode values by replacing "COD" with "Cash on Delivery" and "CC" with "Credit Card".

3. Data Transformation

Rename Columns:

Rename the preferred order category column and the hours spent on app column to match the required naming format.

Create Derived Columns:

Add a new column for complaint status and populate it with "Yes" if a complaint was logged, and "No" otherwise.

Add a new column for churn status and populate it with "Churned" if the customer churned, and "Active" otherwise.

Drop Redundant Columns:

Remove the original numeric churn and complain columns from the table.

4. Data Exploration and Analysis

Execute each analytical query one at a time to retrieve the required metrics:

Customer Status Distribution: Count the total number of active and churned customers.

Churned Customer Metrics: Calculate the average tenure and total cashback amount specifically for churned customers.

Complaint Rate Among Churned: Determine the percentage of churned customers who submitted a complaint.

Top City Tier for Laptop Churn: Identify the city tier with the highest count of churned customers whose preferred order category is Laptop and Accessory.

Top Active Payment Mode: Identify the most frequently used payment mode among active customers.

Single Mobile Buyer Hike: Calculate the total order amount hike from last year for single customers who prefer ordering mobile phones.

UPI Device Registration: Calculate the average number of registered devices for customers who prefer UPI payments.

Largest Customer City Tier: Determine which city tier has the highest overall number of customers.

Top Coupon-Using Gender: Identify which gender utilized the highest total number of coupons.

App Usage by Category: List the total customer count and maximum hours spent on the app for each preferred order category.

High-Satisfaction Credit Card Orders: Calculate the total order count for customers who use credit cards and have the highest satisfaction score.

Complaining Customer Satisfaction: Calculate the average satisfaction score of customers who submitted a complaint.

Categories with More Than 5 Coupons: List the preferred order categories among customers who used more than 5 coupons.

Top 3 Cashback Categories: List the top 3 preferred order categories with the highest average cashback amount.

High-Volume 10-Month Tenure Payment Modes: Identify the preferred payment modes of customer groups whose average tenure is 10 months and who have placed more than 500 total orders.

Distance Category Churn Breakdown: Group customers into four distance tiers (up to 5 km, up to 10 km, up to 15 km, and above 15 km) and display the active versus churned count for each tier.

High-Order Married Tier-1 Customers: List the order details of married customers living in City Tier 1 whose order count exceeds the overall dataset average.

5. Relational Table Creation and Join Analysis

Create Customer Returns Table: Create a new table for customer returns containing return ID as the primary key, customer ID linked as a foreign key to the main customer table, return date, and refund amount.

Insert Return Records: Populate the customer returns table with the eight provided return transactions.

Join and Filter: Combine the customer returns table with the main customer table using an inner join on customer ID, and filter the results to display only customers who have both churned and submitted a complaint.

6. Finalization

Re-enable safe update mode in your MySQL session.

Save your SQL script file and compile all query outputs for final submission.
