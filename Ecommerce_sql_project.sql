-- E-COMMERCE ORDER MANAGEMENT SYSTEM - SQL SCRIPT
-- 1. CREATE TABLES

CREATE DATABASE ecommerce_db;
USE ecommerce_db;
CREATE TABLE IF NOT EXISTS Customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100),
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(20),
    address VARCHAR(200)
);

CREATE TABLE IF NOT EXISTS Products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(100),
    price DECIMAL(10,2),
    stock INT
);
CREATE TABLE IF NOT EXISTS Orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    order_date DATE,
    status VARCHAR(20),
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);

CREATE TABLE IF NOT EXISTS OrderItems (
    order_item_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    product_id INT,
    quantity INT,
    total_amount DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES Products(product_id)
);

CREATE TABLE IF NOT EXISTS Payments (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    payment_amount DECIMAL(10,2),
    payment_date DATE,
    method VARCHAR(20),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id)
);

-- 2. SAMPLE DATA
INSERT INTO Customers (full_name, email, phone, address) VALUES
('Rahul Sharma','rahul@gmail.com','9876543210','Pune'),
('Priya Patil','priya@gmail.com','9988776655','Mumbai');

INSERT INTO Products (product_name, price, stock) VALUES
('Laptop', 55000, 10),
('Smartphone', 20000, 20),
('Headphones', 1500, 50);

INSERT INTO Orders (customer_id, order_date, status) VALUES
(1, '2025-12-01', 'Pending'),
(2, '2025-12-02', 'Pending');

INSERT INTO OrderItems (order_id, product_id, quantity, total_amount) VALUES
(1, 1, 1, 55000),
(1, 3, 2, 3000),
(2, 2, 1, 20000);

INSERT INTO Payments (order_id, payment_amount, payment_date, method) VALUES
(1, 58000, '2025-12-01', 'UPI'),
(2, 20000, '2025-12-02', 'Card');

-- 3. VIEWS
CREATE OR REPLACE VIEW top_selling AS
SELECT p.product_name, SUM(oi.quantity) AS total_sold
FROM OrderItems oi
JOIN Products p ON oi.product_id = p.product_id
GROUP BY p.product_name
ORDER BY total_sold DESC;

-- 4. STORED PROCEDURE: PlaceOrder
DELIMITER $$
CREATE PROCEDURE PlaceOrder(
    IN c_id INT,
    IN p_id INT,
    IN qty INT
)
BEGIN
    DECLARE total DECIMAL(10,2);

    SELECT price * qty INTO total
    FROM Products WHERE product_id = p_id;

    INSERT INTO Orders(customer_id, order_date, status)
    VALUES(c_id, CURDATE(), 'Pending');

    SET @oid = LAST_INSERT_ID();

    INSERT INTO OrderItems(order_id, product_id, quantity, total_amount)
    VALUES(@oid, p_id, qty, total);
END $$
DELIMITER ;

-- 5. TRIGGER: reduce_stock

DROP TRIGGER IF EXISTS reduce_stock;

DELIMITER $$

CREATE TRIGGER reduce_stock
AFTER INSERT ON OrderItems
FOR EACH ROW
BEGIN
    UPDATE Products
    SET stock = stock - NEW.quantity
    WHERE product_id = NEW.product_id;
END$$

DELIMITER ;

-- Analytical total amount of sales
SELECT SUM(payment_amount) AS total_sales FROM Payments;

-- monthly sales
SELECT MONTH(payment_date) AS month, SUM(payment_amount) AS revenue
FROM Payments
GROUP BY month;

-- customer order frequency
SELECT c.full_name, COUNT(o.order_id) AS order_count
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
GROUP BY c.full_name;