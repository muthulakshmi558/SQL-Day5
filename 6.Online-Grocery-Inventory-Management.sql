-- Create database
CREATE DATABASE grocery_db;
USE grocery_db;

-- Categories Table
CREATE TABLE categories (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL
);

-- Suppliers Table
CREATE TABLE suppliers (
    supplier_id INT PRIMARY KEY AUTO_INCREMENT,
    supplier_name VARCHAR(150) NOT NULL,
    contact_info VARCHAR(200)
);

-- Products Table
CREATE TABLE products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(150) NOT NULL,
    product_code VARCHAR(50) UNIQUE,
    category_id INT NOT NULL,
    supplier_id INT NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    quantity INT NOT NULL CHECK (quantity >= 0),
    expiry_date DATE,
    FOREIGN KEY (category_id) REFERENCES categories(category_id),
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
);

-- Stock Logs Table
CREATE TABLE stock_logs (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    product_id INT NOT NULL,
    change_qty INT NOT NULL,
    change_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    note VARCHAR(255),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

INSERT INTO categories (category_name) VALUES ('Beverages');
INSERT INTO suppliers (supplier_name, contact_info) 
VALUES ('Fresh Supply Co.', 'fresh@supply.com');

INSERT INTO products (product_name, product_code, category_id, supplier_id, price, quantity, expiry_date)
VALUES ('Orange Juice', 'OJ1001', 1, 1, 120.50, 50, '2025-12-31');

UPDATE products
SET price = 125.00, quantity = quantity + 20
WHERE product_id = 1 AND price > 0 AND quantity >= 0;


DELETE FROM products
WHERE expiry_date < CURDATE();

-- Drop UNIQUE constraint (MySQL syntax)
ALTER TABLE products DROP INDEX product_code;

-- Recreate UNIQUE constraint
ALTER TABLE products ADD CONSTRAINT unique_product_code UNIQUE (product_code);

START TRANSACTION;

UPDATE products SET price = price * 1.10 WHERE category_id = 1;
SAVEPOINT after_beverages_update;

UPDATE products SET price = price * 1.05 WHERE category_id = 2; -- suppose this fails

-- Rollback to savepoint
ROLLBACK TO after_beverages_update;

COMMIT;

START TRANSACTION;

-- Reduce quantity in products
UPDATE products
SET quantity = quantity - 10
WHERE product_id = 1 AND quantity >= 10;

-- Insert into stock logs
INSERT INTO stock_logs (product_id, change_qty, note)
VALUES (1, -10, 'Sold 10 units');

-- If any query fails, rollback everything
ROLLBACK; -- only if failure occurs

COMMIT; -- if all successful
