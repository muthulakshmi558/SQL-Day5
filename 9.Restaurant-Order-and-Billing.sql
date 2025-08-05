CREATE DATABASE restaurant_system;
USE restaurant_system;

-- Customers Table
CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) UNIQUE
);

-- Menu Items Table
CREATE TABLE menu_items (
    item_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    availability BOOLEAN DEFAULT TRUE
);

-- Orders Table
CREATE TABLE orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    item_id INT NOT NULL,
    quantity INT NOT NULL,
    table_number INT NOT NULL,
    order_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    paid BOOLEAN DEFAULT FALSE,
    CONSTRAINT fk_customer FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    CONSTRAINT fk_item FOREIGN KEY (item_id) REFERENCES menu_items(item_id),
    CONSTRAINT chk_quantity CHECK (quantity <= 10)
);

-- Bills Table
CREATE TABLE bills (
    bill_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL,
    total_amount DECIMAL(10,2) NOT NULL,
    bill_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_order FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE
);

INSERT INTO customers (name, phone) 
VALUES ('John Doe', '9876543210');

INSERT INTO menu_items (name, price) 
VALUES ('Pizza', 500.00);

INSERT INTO orders (customer_id, item_id, quantity, table_number)
VALUES (1, 1, 2, 5);

UPDATE menu_items
SET availability = FALSE
WHERE item_id = 1;

DELETE FROM orders
WHERE paid = FALSE
AND order_time < NOW() - INTERVAL 30 MINUTE;

ALTER TABLE orders MODIFY table_number INT NULL; -- Drop NOT NULL
ALTER TABLE orders MODIFY table_number INT NOT NULL; -- Reapply NOT NULL

START TRANSACTION;

-- Step 1: Create Order
INSERT INTO orders (customer_id, item_id, quantity, table_number)
VALUES (1, 1, 2, 5);

SET @order_id = LAST_INSERT_ID();

-- Step 2: Create Bill
INSERT INTO bills (order_id, total_amount)
SELECT @order_id, (quantity * price)
FROM orders o
JOIN menu_items m ON o.item_id = m.item_id
WHERE o.order_id = @order_id;

-- If no errors, commit
COMMIT;


