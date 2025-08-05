CREATE DATABASE warehouse_inventory_system;
USE warehouse_inventory_system;

-- Products Table
CREATE TABLE products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    stock INT NOT NULL DEFAULT 0
);

-- Suppliers Table
CREATE TABLE suppliers (
    supplier_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL UNIQUE,
    contact_info VARCHAR(255)
);

-- Batches Table
CREATE TABLE batches (
    batch_id INT PRIMARY KEY AUTO_INCREMENT,
    product_id INT NOT NULL,
    manufactured_date DATE NOT NULL,
    expiry_date DATE NOT NULL,
    quantity INT NOT NULL,
    CONSTRAINT fk_batch_product FOREIGN KEY (product_id) REFERENCES products(product_id),
    CONSTRAINT chk_dates CHECK (expiry_date > manufactured_date)
);

-- Deliveries Table
CREATE TABLE deliveries (
    delivery_id INT PRIMARY KEY AUTO_INCREMENT,
    supplier_id INT NOT NULL,
    batch_id INT NOT NULL,

    CONSTRAINT fk_delivery_supplier FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id),
    CONSTRAINT fk_delivery_batch FOREIGN KEY (batch_id) REFERENCES batches(batch_id)
);

INSERT INTO deliveries (supplier_id, batch_id)
VALUES (1, 2);

UPDATE products p
JOIN batches b ON p.product_id = b.product_id
SET p.stock = p.stock + b.quantity
WHERE b.batch_id = 2;

DELETE FROM batches
WHERE expiry_date < CURDATE();

-- Drop FK
ALTER TABLE deliveries DROP FOREIGN KEY fk_delivery_supplier;

-- Recreate FK
ALTER TABLE deliveries
ADD CONSTRAINT fk_delivery_supplier FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id);


START TRANSACTION;

-- Step 1: Insert Batch
INSERT INTO batches (product_id, manufactured_date, expiry_date, quantity)
VALUES (1, '2025-08-01', '2026-08-01', 500);

SET @batch_id = LAST_INSERT_ID();

-- Step 2: Insert Delivery
INSERT INTO deliveries (supplier_id, batch_id)
VALUES (1, @batch_id);

-- Step 3: Update Stock
UPDATE products
SET stock = stock + 500
WHERE product_id = 1;

-- Commit if all successful
COMMIT;
