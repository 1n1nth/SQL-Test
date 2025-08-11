-- ##############################################################
-- # Project: Retail Sales Analysis
-- #
-- # Description: This script creates a database schema for a
-- # retail store, inserts sample data, and runs advanced queries
-- # to analyze sales, customers, and product performance.
-- ##############################################################


----------------------------------------------------------------
-- Database Schema Setup
--
-- This section creates the four core tables for the project.
-- We use foreign keys to establish relationships, which is a
-- critical component of a well-designed relational database.
----------------------------------------------------------------

-- Drop tables if they exist to allow for re-running the script
DROP TABLE IF EXISTS Sales;
DROP TABLE IF EXISTS Products;
DROP TABLE IF EXISTS Customers;
DROP TABLE IF EXISTS Employees;

-- Table to store product information
CREATE TABLE Products (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    price DECIMAL(10, 2) NOT NULL
);

-- Table to store customer information
CREATE TABLE Customers (
    customer_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE,
    join_date DATE NOT NULL
);

-- Table to store employee information
CREATE TABLE Employees (
    employee_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    hire_date DATE NOT NULL
);

-- Central fact table for all sales transactions
CREATE TABLE Sales (
    sale_id SERIAL PRIMARY KEY,
    transaction_date DATE NOT NULL,
    product_id INT NOT NULL,
    customer_id INT,
    employee_id INT NOT NULL,
    quantity INT NOT NULL,
    total_price DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (product_id) REFERENCES Products(product_id),
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id),
    FOREIGN KEY (employee_id) REFERENCES Employees(employee_id)
);


----------------------------------------------------------------
-- Sample Data Insertion
--
-- This section populates the tables with sample data to make
-- the queries runnable and verifiable.
----------------------------------------------------------------

-- Insert sample products
INSERT INTO Products (product_name, category, price) VALUES
('T-Shirt', 'Apparel', 25.00),
('Jeans', 'Apparel', 60.00),
('Laptop', 'Electronics', 1200.00),
('Mouse', 'Electronics', 35.00),
('Coffee Mug', 'Home Goods', 15.00),
('Desk Lamp', 'Home Goods', 45.00),
('Notebook', 'Office Supplies', 8.00);

-- Insert sample customers
INSERT INTO Customers (first_name, last_name, email, join_date) VALUES
('Alice', 'Smith', 'alice@email.com', '2023-01-10'),
('Bob', 'Johnson', 'bob@email.com', '2023-01-15'),
('Charlie', 'Brown', 'charlie@email.com', '2023-02-20');

-- Insert sample employees
INSERT INTO Employees (first_name, last_name, hire_date) VALUES
('David', 'Miller', '2022-05-01'),
('Emily', 'Jones', '2022-06-15');

-- Insert sample sales transactions
INSERT INTO Sales (transaction_date, product_id, customer_id, employee_id, quantity, total_price) VALUES
('2023-03-01', 1, 1, 1, 2, 50.00), -- Alice buys 2 T-Shirts
('2023-03-05', 3, 2, 2, 1, 1200.00), -- Bob buys 1 Laptop
('2023-03-06', 4, 1, 1, 1, 35.00), -- Alice buys 1 Mouse
('2023-03-10', 5, 3, 2, 3, 45.00), -- Charlie buys 3 Coffee Mugs
('2023-03-12', 2, 2, 1, 1, 60.00), -- Bob buys 1 Jeans
('2023-04-01', 1, 3, 2, 1, 25.00), -- Charlie buys 1 T-Shirt
('2023-04-05', 6, 1, 1, 1, 45.00); -- Alice buys 1 Desk Lamp


----------------------------------------------------------------
-- Advanced SQL Queries for Analysis
--
-- This section contains a series of queries that demonstrate
-- a range of skills, from simple aggregation to advanced
-- window functions and CTEs.
----------------------------------------------------------------

-- 1. Calculate total revenue by product category
-- Uses JOIN and GROUP BY to aggregate sales data by category.
SELECT
    p.category,
    SUM(s.total_price) AS total_revenue
FROM Sales s
JOIN Products p ON s.product_id = p.product_id
GROUP BY p.category
ORDER BY total_revenue DESC;

-- 2. Find the top 3 employees by total sales
-- Uses JOIN and GROUP BY to aggregate sales per employee,
-- then orders and limits the results.
SELECT
    e.first_name,
    e.last_name,
    SUM(s.total_price) AS total_sales
FROM Sales s
JOIN Employees e ON s.employee_id = e.employee_id
GROUP BY e.employee_id
ORDER BY total_sales DESC
LIMIT 3;

-- 3. Analyze monthly sales trends
-- Uses the EXTRACT function to get the year and month from
-- the transaction date for trend analysis.
SELECT
    EXTRACT(YEAR FROM transaction_date) AS sales_year,
    EXTRACT(MONTH FROM transaction_date) AS sales_month,
    SUM(total_price) AS monthly_revenue
FROM Sales
GROUP BY sales_year, sales_month
ORDER BY sales_year, sales_month;

-- 4. Find products with above-average sales
-- Demonstrates a subquery to find the average total price
-- and then filters sales based on that value.
SELECT
    p.product_name,
    s.total_price
FROM Sales s
JOIN Products p ON s.product_id = p.product_id
WHERE s.total_price > (SELECT AVG(total_price) FROM Sales)
ORDER BY s.total_price DESC;

-- 5. Find customers who have bought from every category
-- A more advanced query using GROUP BY and HAVING to
-- check if a customer's distinct category count matches
-- the total number of categories in the store.
SELECT
    c.first_name,
    c.last_name
FROM Sales s
JOIN Products p ON s.product_id = p.product_id
JOIN Customers c ON s.customer_id = c.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING COUNT(DISTINCT p.category) = (SELECT COUNT(DISTINCT category) FROM Products);

-- 6. Find the best-selling product in each category using a CTE and a window function
-- This is a professional-level query.
-- The CTE (Common Table Expression) creates a temporary result set.
-- The window function (ROW_NUMBER()) ranks products within each category.
-- The final SELECT statement filters for the top-ranked product in each category.
WITH ProductSalesRank AS (
    SELECT
        p.category,
        p.product_name,
        SUM(s.quantity) AS total_quantity_sold,
        -- Rank products within each category based on quantity sold
        ROW_NUMBER() OVER(PARTITION BY p.category ORDER BY SUM(s.quantity) DESC) AS rank
    FROM Sales s
    JOIN Products p ON s.product_id = p.product_id
    GROUP BY p.category, p.product_name
)
SELECT
    category,
    product_name,
    total_quantity_sold
FROM ProductSalesRank
WHERE rank = 1;
