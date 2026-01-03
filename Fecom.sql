-- create the database
CREATE DATABASE IF NOT EXISTS Fecom;
Use Fecom;

-- create tables
CREATE TABLE Location (
    PostalCode VARCHAR(20) PRIMARY KEY,
    LAT FLOAT,
    LON FLOAT,
    City VARCHAR(50),
    Country VARCHAR(50),
    CountryCode VARCHAR(10)
);

CREATE TABLE Customer (
    CustomerID VARCHAR(50) PRIMARY KEY,
    FirstOrderDate DATE,
    PostalCode VARCHAR(20),
    Gender VARCHAR(10),
    BirthYear INT,
    FOREIGN KEY (PostalCode) REFERENCES Location(PostalCode)
);

CREATE TABLE Seller (
    SellerID VARCHAR(50) PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    PostalCode VARCHAR(20),
    FOREIGN KEY (PostalCode) REFERENCES Location(PostalCode)
);

CREATE TABLE Product (
    ProductID VARCHAR(50) PRIMARY KEY,
    SellerID VARCHAR(50),
    Category VARCHAR(50),
    Price FLOAT,
    Weight FLOAT,
    `Length` FLOAT,
    Height FLOAT,
    Width FLOAT,
    FOREIGN KEY (SellerID) REFERENCES Seller(SellerID)
);

CREATE TABLE `Order` (
    OrderID VARCHAR(50) PRIMARY KEY,
    CustomerID VARCHAR(50),
    ShippingLimitDate DATETIME,
    Status VARCHAR(20),
    PurchaseDatetime DATETIME,
    PaymentApprovedDatetime DATETIME,
    DeliveredToCarrierDatetime DATETIME,
    ShippingFee FLOAT,
    PaymentMethod VARCHAR(20),
    PaymentSequenceNumber INT,
    PaymentTotal FLOAT,
    Installments INT,
    EstimatedDeliveryDate DATE,
    DeliveredToCustomerDatetime DATETIME,
    FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID)
);

CREATE TABLE Order_Product (
    OrderID VARCHAR(50),
    ProductID VARCHAR(50),
    PRIMARY KEY (OrderID, ProductID),
    FOREIGN KEY (OrderID) REFERENCES `Order`(OrderID),
    FOREIGN KEY (ProductID) REFERENCES Product(ProductID)
);

CREATE TABLE Review (
    ReviewID VARCHAR(50) PRIMARY KEY,
    OrderID VARCHAR(50),
    CommentTitle VARCHAR(100),
    CommentContent VARCHAR(500),
    Score INT,
    CreateDate DATE,
    ReplyDatetime DATETIME,
    FOREIGN KEY (OrderID) REFERENCES `Order`(OrderID)
);

-- create 4 users base on their roles
CREATE USER IF NOT EXISTS 'admin_user'@'localhost' IDENTIFIED BY 'Admin123!';
CREATE USER IF NOT EXISTS 'data_analyst'@'localhost' IDENTIFIED BY 'Analyst123!';
CREATE USER IF NOT EXISTS 'customer_user'@'localhost' IDENTIFIED BY 'Customer123!';
CREATE USER IF NOT EXISTS 'seller_user'@'localhost' IDENTIFIED BY 'Seller123!';

-- admin user has all privileges
GRANT ALL PRIVILEGES ON fecom_db.* TO 'admin_user'@'localhost';
GRANT GRANT OPTION ON fecom_db.* TO 'admin_user'@'localhost';

-- DBA: only select and insert, no update and delete
GRANT SELECT, INSERT ON fecom_db.* TO 'data_analyst'@'localhost';

SELECT user, host FROM mysql.user WHERE user LIKE '%user';

SHOW GRANTS FOR 'admin_user'@'localhost';
SHOW GRANTS FOR 'data_analyst'@'localhost';
SHOW GRANTS FOR 'customer_user'@'localhost';
SHOW GRANTS FOR 'seller_user'@'localhost';

CREATE OR REPLACE VIEW v_customer_dashboard AS
SELECT 
    c.CustomerID, c.FirstOrderDate, c.Gender, c.BirthYear,
    o.OrderID, o.Status, o.PurchaseDatetime as PurchaseTimestamp, 
    o.PaymentTotal, o.ShippingFee, o.PaymentMethod,
    p.ProductID, p.Category, p.Price, p.Weight,
    r.Score, r.CommentTitle, r.CommentContent, r.CreateDate as ReviewDate
FROM Customer c
LEFT JOIN `Order` o ON c.CustomerID = o.CustomerID
LEFT JOIN Order_Product op ON o.OrderID = op.OrderID
LEFT JOIN Product p ON op.ProductID = p.ProductID
LEFT JOIN Review r ON o.OrderID = r.OrderID;
GRANT SELECT ON fecom_db.v_customer_dashboard TO 'customer_user'@'localhost';

CREATE OR REPLACE VIEW v_seller_management AS
SELECT 
    s.SellerID, s.Name AS SellerName, s.PostalCode,
    p.ProductID, p.Category, p.Price, p.Weight, p.Length, p.Height, p.Width,
    COUNT(op.OrderID) AS TotalOrders,
    AVG(r.Score) AS AvgRating
FROM Seller s
JOIN Product p ON s.SellerID = p.SellerID
LEFT JOIN Order_Product op ON p.ProductID = op.ProductID
LEFT JOIN `Order` o ON op.OrderID = o.OrderID
LEFT JOIN Review r ON o.OrderID = r.OrderID
GROUP BY s.SellerID, p.ProductID;
GRANT SELECT, UPDATE ON fecom_db.v_seller_management TO 'seller_user'@'localhost';

FLUSH PRIVILEGES;

-- import data
SHOW VARIABLES LIKE 'secure_file_priv';
SET SQL_SAFE_UPDATES = 0;
SET sql_mode = '';
SET FOREIGN_KEY_CHECKS = 0;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/location.csv'
INTO TABLE fecom.location
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"' 
LINES TERMINATED BY '\n' 
IGNORE 1 ROWS 
(
    PostalCode,
    LAT,
    LON,
    Country,
    City,
    CountryCode
);

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/seller.csv' 
INTO TABLE seller
CHARACTER SET utf8mb4 
FIELDS TERMINATED BY ','
ENCLOSED BY '"' 
LINES TERMINATED BY '\n' 
IGNORE 1 ROWS
(
    SellerID,
    `Name`,
    @PostalCode
)
SET PostalCode = TRIM(TRAILING '\n' FROM TRIM(TRAILING '\r' FROM @PostalCode));

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/customer.csv' 
INTO TABLE customer
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
ENCLOSED BY '"' 
LINES TERMINATED BY '\n' 
IGNORE 1 ROWS
(
    CustomerID,
    FirstOrderDate,
    PostalCode,
    Gender,
    @Age,
    BirthYear
);

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/order.csv'
INTO TABLE `Order`
CHARACTER SET utf8mb4 
FIELDS TERMINATED BY ','
ENCLOSED BY '"' 
LINES TERMINATED BY '\n' 
IGNORE 1 ROWS
(
	OrderID,
    CustomerID,
    ShippingLimitDate,
	Status,
	@CustomerStartDate,
    PurchaseDatetime,
    PaymentApprovedDatetime,
    DeliveredToCarrierDatetime,
    ShippingFee,
    PaymentMethod,
    PaymentSequenceNumber,
    PaymentTotal,
    Installments,
    EstimatedDeliveryDate,
    DeliveredToCustomerDatetime
);

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/product.csv' 
INTO TABLE product
CHARACTER SET utf8mb4 
FIELDS TERMINATED BY ','
ENCLOSED BY '"' 
LINES TERMINATED BY '\n' 
IGNORE 1 ROWS
(
	ProductID,
	SellerID,
	Category,
	Price,
	Weight,
	Length,
	Height,
	Width
);

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/order_product.csv' 
INTO TABLE order_product
CHARACTER SET utf8mb4 
FIELDS TERMINATED BY ','
ENCLOSED BY '"' 
LINES TERMINATED BY '\n' 
IGNORE 1 ROWS
(
	OrderID,
    @ProductID
)
SET ProductID = TRIM(TRAILING '\n' FROM TRIM(TRAILING '\r' FROM @ProductID));

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/review.csv' 
INTO TABLE review
CHARACTER SET utf8mb4 
FIELDS TERMINATED BY ','
ENCLOSED BY '"' 
LINES TERMINATED BY '\n' 
IGNORE 1 ROWS
(
	ReviewID,
	OrderID,
	CommentTitle,
	CommentContent,
    Score,
	CreateDate,
	ReplyDatetime
);

-- create index to reduce running time
-- Location
CREATE INDEX idx_location_city ON Location(City);
CREATE INDEX idx_location_country ON Location(Country);

-- Customer
-- FK + location analysis
ALTER TABLE Customer ADD INDEX idx_customer_postal (PostalCode);
-- fist order date
ALTER TABLE Customer ADD INDEX idx_customer_firstorder (FirstOrderDate);
-- gender + birthyear (demographic analysis)
CREATE INDEX idx_customer_gender_birth ON Customer(Gender, BirthYear);

-- Seller
-- FK + demographic analysis
ALTER TABLE Seller ADD INDEX idx_seller_postal (PostalCode);
-- sellername (fuzzy query)
CREATE INDEX idx_seller_name ON Seller(Name);

-- Product
-- FK
ALTER TABLE Product ADD INDEX idx_product_seller (SellerID);
ALTER TABLE Product ADD INDEX idx_product_category(Category);
-- category & price
CREATE INDEX idx_product_cat_price ON Product(Category, Price);

-- Order
-- FK
ALTER TABLE `Order` ADD INDEX idx_order_customer (CustomerID);
-- purchase, payment, delivered estimated date
ALTER TABLE `Order` ADD INDEX idx_order_purchase (PurchaseDatetime);
ALTER TABLE `Order` ADD INDEX idx_order_payment (PaymentApprovedDatetime);
ALTER TABLE `Order` ADD INDEX idx_order_delivered (DeliveredToCustomerDatetime);
ALTER TABLE `Order` ADD INDEX idx_order_estimated (EstimatedDeliveryDate);
-- status
ALTER TABLE `Order` ADD INDEX idx_order_status (Status);
-- financial analysis
CREATE INDEX idx_order_payment_total ON `Order`(PaymentMethod, PaymentTotal);
-- customer + purchase date
CREATE INDEX idx_order_cust_time ON `Order`(CustomerID, PurchaseDatetime);

-- Review
-- FK
ALTER TABLE Review ADD INDEX idx_review_order (OrderID);
-- score trend
ALTER TABLE Review ADD INDEX idx_review_create (CreateDate);

-- index overview
SELECT 
    TABLE_NAME, 
    INDEX_NAME, 
    COLUMN_NAME, 
    NON_UNIQUE, 
    INDEX_TYPE
FROM information_schema.STATISTICS 
WHERE TABLE_SCHEMA = 'fecom'
ORDER BY TABLE_NAME, INDEX_NAME, SEQ_IN_INDEX;

-- Data Deletion, Modification and Common Queries
-- Scenario 1: Customer Information Update

-- View customer information
SELECT * FROM Customer WHERE CustomerID = '7c396fd4830fd04220f754e42b4e5bff';

-- Update customer gender information (assuming previous entry was incorrect)
UPDATE Customer 
SET Gender = 'Female' 
WHERE CustomerID = '7c396fd4830fd04220f754e42b4e5bff';

-- Update customer postal code
UPDATE Customer 
SET PostalCode = 'DE-10115' 
WHERE CustomerID = '7c396fd4830fd04220f754e42b4e5bff';

-- Scenario 2: Delete Malicious Reviews
-- First check the reviews to be deleted
SELECT * FROM Review WHERE Score = 1 AND CommentContent LIKE 'Bad choice%';

-- Delete low-score malicious reviews
DELETE FROM Review 
WHERE Score = 1 AND CreateDate = '2024-03-01';

-- Scenario 3: Product Price Adjustment
-- View products in specific category
SELECT ProductID, Category, Price FROM Product WHERE Category = 'Perfumery';

-- Adjust perfume product prices (10% price increase)
UPDATE Product 
SET Price = Price * 1.1 
WHERE Category = 'Perfumery';

-- Scenario 4: Order Status Update
-- Update order status to shipped
UPDATE `Order` 
SET Status = 'shipped', 
    DeliveredToCarrierDatetime = NOW() 
WHERE OrderID = 'e481f51cbdc54678b7cc49136f2d6af7'
AND Status = 'approved';

-- Multi-Table Operations
-- Scenario 5: Delete Customer and Related Data (Account Deletion Request)
-- Start transaction
START TRANSACTION;

-- 1. First delete related reviews
DELETE r FROM Review r
JOIN `Order` o ON r.OrderID = o.OrderID
WHERE o.CustomerID = '1a31f48887f7394353577d5d19aa0ec0';

-- 2. Delete order-product associations
DELETE op FROM Order_Product op
JOIN `Order` o ON op.OrderID = o.OrderID
WHERE o.CustomerID = '64aa7e43d35ce01cad8bcaee988593ea';

-- 3. Delete orders
DELETE FROM `Order` WHERE CustomerID = '4cfa5155cf7cff8eb15e0b12041d058e';

-- 4. Finally delete customer
DELETE FROM Customer WHERE CustomerID = '19a1aaf98489ddf00c16ada82447e21e';

-- Scenario 6: Bulk Update Seller Information
-- Update German sellers' country code
UPDATE Seller s
JOIN Location l ON s.PostalCode = l.PostalCode
SET s.Name = CONCAT(s.Name, ' (DE)')
WHERE l.CountryCode = 'DE';

-- Scenario 7: Update Product Prices Based on Sales Performance
-- Increase prices for best-selling products
UPDATE Product p
JOIN (
    SELECT ProductID, COUNT(OrderID) as SalesCount
    FROM Order_Product
    GROUP BY ProductID
    HAVING SalesCount > 50
) as BestSellers ON p.ProductID = BestSellers.ProductID
SET p.Price = p.Price * 1.15; -- 15% price increase

-- Scenario 8: Update High-Value Customer Order Status
-- Prioritize processing for high-value customers (total spend > 1000)
UPDATE `Order`
SET Status = 'priority_processing'
WHERE CustomerID IN (
    SELECT CustomerID 
    FROM (
        SELECT o.CustomerID, SUM(o.PaymentTotal) as TotalSpent
        FROM `Order` o
        GROUP BY o.CustomerID
        HAVING TotalSpent > 1000
    ) as HighValueCustomers
)
AND Status = 'processing';

-- Views and Stored Procedures Creation
-- View 1: Customer Order Summary View
CREATE VIEW CustomerOrderSummary AS
SELECT 
    c.CustomerID,
    c.Gender,
    c.BirthYear,
    l.City,
    l.Country,
    COUNT(o.OrderID) as TotalOrders,
    SUM(o.PaymentTotal) as TotalSpent,
    Avg(r.Score) as AverageScore,
    MAX(o.PurchaseDatetime) as LastOrderDate
FROM Customer c
LEFT JOIN `Order` o ON c.CustomerID = o.CustomerID
LEFT JOIN Location l ON c.PostalCode = l.PostalCode
LEFT JOIN Review r ON o.OrderID = r.OrderID
GROUP BY c.CustomerID, c.Gender, c.BirthYear, l.City, l.Country;

-- View 2: Top Selling Products View
CREATE VIEW TopSellingProducts AS
SELECT 
    p.ProductID,
    p.Category,
    p.Price,
    s.Name as SellerName,
    Avg(r.Score) as AverageScore,
    SUM(o.PaymentTotal)-SUM(o.ShippingFee) as TotalProfit,
    COUNT(DISTINCT o.CustomerID) as UniqueCustomers
FROM Order_Product op
LEFT JOIN product p on op.ProductID = p.ProductID
LEFT JOIN Seller s ON p.SellerID = s.SellerID
LEFT JOIN `Order` o ON op.OrderID = o.OrderID
LEFT JOIN Review r ON o.OrderID = r.OrderID
WHERE p.ProductID is not null
GROUP BY p.ProductID
ORDER BY TotalProfit DESC;

-- View 3: Seller Performance View
CREATE VIEW SellerPerformance AS
SELECT 
    s.SellerID,
    s.Name as SellerName,
    l.City,
    l.Country,
    COUNT(DISTINCT p.ProductID) as ProductCount,
    COUNT(DISTINCT op.OrderID) as TotalOrders,
    SUM(o.PaymentTotal) as TotalSales,
    AVG(TIMESTAMPDIFF(DAY, o.PurchaseDatetime, o.DeliveredToCarrierDatetime)) as AvgDeliveryDays,
    COUNT(DISTINCT o.CustomerID) as CustomerCount
FROM Seller s
LEFT JOIN Location l ON s.PostalCode = l.PostalCode
LEFT JOIN Product p ON s.SellerID = p.SellerID
LEFT JOIN Order_Product op ON p.ProductID = op.ProductID
LEFT JOIN `Order` o ON op.OrderID = o.OrderID
LEFT JOIN Review r ON o.OrderID = r.OrderID
GROUP BY s.SellerID;

-- View 4: Monthly Sales Analytics View
CREATE VIEW MonthlySalesAnalytics AS
SELECT 
    DATE_FORMAT(o.PurchaseDateTime, '%Y-%m') as MonthYear,
    p.Category,
    COUNT(DISTINCT o.OrderID) as OrderCount,
    COUNT(DISTINCT o.CustomerID) as CustomerCount,
    SUM(o.PaymentTotal) as TotalRevenue,
    AVG(o.PaymentTotal) as AvgOrderValue,
    AVG(r.Score) as AvgRating,
    SUM(o.ShippingFee) as TotalShippingCost
FROM `Order` o
JOIN Order_Product op ON o.OrderID = op.OrderID
JOIN Product p ON op.ProductID = p.ProductID
LEFT JOIN Review r ON o.OrderID = r.OrderID
WHERE o.Status = 'delivered'
GROUP BY DATE_FORMAT(o.PurchaseDateTime, '%Y-%m'), p.Category;

-- Stored Procedures
-- 1. Safely delete customer and all related data (encapsulates Scenario 5)
DELIMITER //
CREATE PROCEDURE SafeDeleteCustomer(IN target_customer_id VARCHAR(50))
BEGIN
    DECLARE customer_exists INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Error occurred during deletion process' as Result;
    END;
    
    -- Check if customer exists
    SELECT COUNT(*) INTO customer_exists FROM Customer WHERE CustomerID = target_customer_id;
    
    IF customer_exists = 0 THEN
        SELECT 'Customer not found' as Result;
    ELSE
        START TRANSACTION;
        
        -- 1. First delete related reviews
        DELETE r FROM Review r
        JOIN `Order` o ON r.OrderID = o.OrderID
        WHERE o.CustomerID = target_customer_id;
        
        -- 2. Delete order-product associations
        DELETE op FROM Order_Product op
        JOIN `Order` o ON op.OrderID = o.OrderID
        WHERE o.CustomerID = target_customer_id;
        
        -- 3. Delete orders
        DELETE FROM `Order` WHERE CustomerID = target_customer_id;
        
        -- 4. Finally delete customer
        DELETE FROM Customer WHERE CustomerID = target_customer_id;
        
        COMMIT;
        SELECT CONCAT('Customer ', target_customer_id, ' and all related data deleted successfully') as Result;
    END IF;
END //
DELIMITER ;

CALL SafeDeleteCustomer('0000366f3b9a7992bf8c76cfdf3221e2');

-- 2.Bulk adjust product prices by category (encapsulates Scenario 3)
DELIMITER //
CREATE PROCEDURE BulkAdjustProductPrices(
    IN category_name VARCHAR(50),
    IN adjustment_rate DECIMAL(5,3)
)
BEGIN
    DECLARE affected_rows INT;
    DECLARE category_exists INT DEFAULT 0;
    
    -- Check if category exists
    SELECT COUNT(*) INTO category_exists FROM Product WHERE Category = category_name LIMIT 1;
    
    IF category_exists = 0 THEN
        SELECT 'Category not found' as Result;
    ELSE
        START TRANSACTION;
        
        UPDATE Product 
        SET Price = Price * adjustment_rate 
        WHERE Category = category_name;
        
        SET affected_rows = ROW_COUNT();
        COMMIT;
        
        SELECT CONCAT('Successfully updated ', affected_rows, ' products in category "', category_name, '"') as Result;
    END IF;
END //
DELIMITER ;

CALL BulkAdjustProductPrices('Perfumery', 1.1); 

-- 3.Safely delete malicious reviews with preview (encapsulates Scenario 2)
DELIMITER //
CREATE PROCEDURE SafeDeleteMaliciousReviews(
    IN min_score INT,
    IN keyword_pattern VARCHAR(100),
    IN target_date DATE
)
BEGIN
    DECLARE review_count INT DEFAULT 0;
    
    -- First, count how many reviews will be affected
    SELECT COUNT(*) INTO review_count 
    FROM Review 
    WHERE Score <= min_score 
    AND CommentContent LIKE CONCAT('%', keyword_pattern, '%')
    AND CreateDate = target_date;
    
    IF review_count = 0 THEN
        SELECT 'No reviews match the specified criteria' as Result;
    ELSE
        -- Show preview of reviews to be deleted
        SELECT 'PREVIEW - Reviews to be deleted:' as Message;
        SELECT ReviewID, OrderID, Score, CommentContent, CreateDate 
        FROM Review 
        WHERE Score <= min_score 
        AND CommentContent LIKE CONCAT('%', keyword_pattern, '%')
        AND CreateDate = target_date;
        
        -- Ask for confirmation (in real scenario, this would be application logic)
        SELECT CONCAT('Found ', review_count, ' reviews matching criteria. Execute DELETE statement to proceed.') as Confirmation;
    END IF;
END //
DELIMITER ;

CALL SafeDeleteMaliciousReviews(5,'sait','2024-06-19');

-- 4. Update order status to shipped with timestamp (encapsulates Scenario 4)
DELIMITER //
CREATE PROCEDURE UpdateOrderToShipped(IN target_order_id VARCHAR(50))
BEGIN
    DECLARE order_exists INT DEFAULT 0;
    DECLARE current_status VARCHAR(20);
    
    SELECT Status INTO current_status 
    FROM `Order` 
    WHERE OrderID = target_order_id;
    
    IF current_status IS NULL THEN
        SELECT 'Order not found' as Result;
    ELSEIF current_status != 'approved' THEN
        SELECT CONCAT('Order status is "', current_status, '". Only "approved" orders can be shipped.') as Result;
    ELSE
        START TRANSACTION;
        
        UPDATE `Order` 
        SET Status = 'shipped', 
            DeliveredToCarrierDatetime = NOW() 
        WHERE OrderID = target_order_id;
        
        COMMIT;
        SELECT CONCAT('Order ', target_order_id, ' status updated to "shipped"') as Result;
    END IF;
END //
DELIMITER ;

CALL UpdateOrderToShipped('00229e4e43f7a7e0b9dd819ad43268d3');

-- 5.Get Customer Purchase History
DELIMITER //
CREATE PROCEDURE GetCustomerPurchaseHistory(IN customer_id VARCHAR(50))
BEGIN
    SELECT 
        o.OrderID,
        o.PurchaseDatetime,
        o.PaymentTotal,
        o.Status,
        GROUP_CONCAT(DISTINCT p.Category) as ProductCategories,
        COUNT(op.ProductID) as ProductCount,
        r.Score as ReviewScore,
        r.CommentContent as ReviewComment
    FROM `Order` o
    JOIN Order_Product op ON o.OrderID = op.OrderID
    JOIN Product p ON op.ProductID = p.ProductID
    LEFT JOIN Review r ON o.OrderID = r.OrderID
    WHERE o.CustomerID = customer_id
    GROUP BY o.OrderID, o.PurchaseDatetime, o.PaymentTotal, o.Status, r.Score, r.CommentContent
	ORDER BY o.PurchaseDatetime DESC;
END //
DELIMITER ;

CALL GetCustomerPurchaseHistory('871766c5855e863f6eccc05f988b23cb');

-- 6.Update Product Price with Audit
DELIMITER //
CREATE PROCEDURE UpdateProductPrice(
    IN product_id VARCHAR(50),
    IN new_price DECIMAL(10,2),
    IN updated_by VARCHAR(50)
)
BEGIN
    DECLARE old_price DECIMAL(10,2);
    
    -- Get current price
    SELECT Price INTO old_price FROM Product WHERE ProductID = product_id;
    
    -- Start transaction
    START TRANSACTION;
    
    -- Update product price
    UPDATE Product 
    SET Price = new_price 
    WHERE ProductID = product_id;
    
    -- Commit transaction
    COMMIT;
    
    -- Return success message
    SELECT CONCAT('Price updated from ', old_price, ' to ', new_price) as Result;
END //
DELIMITER ;

CALL UpdateProductPrice('1e9e8ef04dbcff4541ed26657ea517e5', 15.99, 'admin_user');

-- 7. Calculate Customer Lifetime Value
DELIMITER //
CREATE PROCEDURE CalculateCustomerLTV(IN customer_id VARCHAR(50))
BEGIN
    SELECT 
        c.CustomerID,
        c.Gender,
        c.BirthYear,
        l.City,
        l.Country,
        COUNT(o.OrderID) as TotalOrders,
        SUM(o.PaymentTotal) as TotalSpent,
        AVG(o.PaymentTotal) as AvgOrderValue,
        MIN(o.PurchaseDatetime) as FirstOrderDate,
        MAX(o.PurchaseDatetime) as LastOrderDate,
        DATEDIFF(MAX(o.PurchaseDatetime), MIN(o.PurchaseDatetime)) as CustomerLifespanDays,
        AVG(r.Score) as AvgRating,
        CASE 
            WHEN SUM(o.PaymentTotal) > 1000 THEN 'VIP'
            WHEN SUM(o.PaymentTotal) > 500 THEN 'Premium'
            WHEN SUM(o.PaymentTotal) > 100 THEN 'Regular'
            ELSE 'New'
        END as CustomerTier
    FROM Customer c
    LEFT JOIN `Order` o ON c.CustomerID = o.CustomerID
    LEFT JOIN Location l ON c.PostalCode = l.PostalCode
    LEFT JOIN Review r ON o.OrderID = r.OrderID
    WHERE c.CustomerID = customer_id
    GROUP BY c.CustomerID, c.Gender, c.BirthYear, l.City, l.Country;
END //
DELIMITER ;

CALL CalculateCustomerLTV('7c396fd4830fd04220f754e42b4e5bff');