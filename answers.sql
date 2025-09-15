-- Solution for 1NF normalization
-- We need to split the comma-separated Products values into individual rows

-- Method 1: Using a recursive CTE to split the Products column
WITH RECURSIVE SplitProducts AS (
    SELECT 
        OrderID,
        CustomerName,
        TRIM(SUBSTRING_INDEX(Products, ',', 1)) AS Product,
        SUBSTRING(Products, LENGTH(SUBSTRING_INDEX(Products, ',', 1)) + 2) AS RemainingProducts
    FROM ProductDetail
    WHERE Products IS NOT NULL AND Products != ''
    
    UNION ALL
    
    SELECT 
        OrderID,
        CustomerName,
        TRIM(SUBSTRING_INDEX(RemainingProducts, ',', 1)) AS Product,
        SUBSTRING(RemainingProducts, LENGTH(SUBSTRING_INDEX(RemainingProducts, ',', 1)) + 2) AS RemainingProducts
    FROM SplitProducts
    WHERE RemainingProducts IS NOT NULL AND RemainingProducts != ''
)

-- Final query to get 1NF compliant data
SELECT 
    OrderID,
    CustomerName,
    TRIM(Product) AS Product
FROM SplitProducts
WHERE Product IS NOT NULL AND Product != ''
ORDER BY OrderID, Product;


-- Solution for 2NF normalization
-- We need to remove partial dependencies by separating CustomerName from OrderDetails

-- Step 1: Create Orders table (removes partial dependency)
CREATE TABLE Orders AS
SELECT DISTINCT 
    OrderID,
    CustomerName
FROM OrderDetails;

-- Step 2: Create OrderProducts table (maintains product details)
CREATE TABLE OrderProducts AS
SELECT 
    OrderID,
    Product,
    Quantity
FROM OrderDetails;

-- Verify the 2NF structure
SELECT 'Orders Table:' AS TableName;
SELECT * FROM Orders ORDER BY OrderID;

SELECT 'OrderProducts Table:' AS TableName;
SELECT * FROM OrderProducts ORDER BY OrderID, Product;