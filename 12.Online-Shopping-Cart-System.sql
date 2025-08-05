CREATE DATABASE shopping_cart_system;
USE shopping_cart_system;

-- Users Table
CREATE TABLE users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL
);

-- Products Table
CREATE TABLE products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    stock INT NOT NULL
);

-- Cart Items Table
CREATE TABLE cart_items (
    cart_item_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    added_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_user FOREIGN KEY (user_id) REFERENCES users(user_id),
    CONSTRAINT fk_product FOREIGN KEY (product_id) REFERENCES products(product_id),
    CONSTRAINT chk_quantity CHECK (quantity BETWEEN 1 AND 10),
    CONSTRAINT unique_cart UNIQUE (user_id, product_id) -- prevent duplicate same-product entries
);

-- Orders Table
CREATE TABLE orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    total_amount DECIMAL(10,2) NOT NULL,
    CONSTRAINT fk_order_user FOREIGN KEY (user_id) REFERENCES users(user_id)
);

INSERT INTO cart_items (user_id, product_id, quantity)
VALUES (1, 2, 3);

-- Update quantity in cart
UPDATE cart_items
SET quantity = 5
WHERE cart_item_id = 1;

-- Calculate total price for cart
SELECT SUM(ci.quantity * p.price) AS total_price
FROM cart_items ci
JOIN products p ON ci.product_id = p.product_id
WHERE ci.user_id = 1;

DELETE FROM cart_items
WHERE added_at < NOW() - INTERVAL 7 DAY;

-- Drop constraint
ALTER TABLE cart_items DROP INDEX unique_cart;

-- Re-add constraint
ALTER TABLE cart_items ADD CONSTRAINT unique_cart UNIQUE (user_id, product_id);

START TRANSACTION;

-- Step 1: Create Order
INSERT INTO orders (user_id, total_amount)
SELECT user_id, SUM(ci.quantity * p.price)
FROM cart_items ci
JOIN products p ON ci.product_id = p.product_id
WHERE ci.user_id = 1
GROUP BY user_id;

SET @order_id = LAST_INSERT_ID();

-- Step 2: Update Product Stock
UPDATE products p
JOIN cart_items ci ON p.product_id = ci.product_id
SET p.stock = p.stock - ci.quantity
WHERE ci.user_id = 1;

-- Step 3: Clear Cart
DELETE FROM cart_items WHERE user_id = 1;

-- Commit transaction
COMMIT;
