-- Step 1: Create the database
CREATE DATABASE vehicle_rental_db;

-- Step 2: Use the database
USE vehicle_rental_db;

-- VEHICLES table
CREATE TABLE vehicles (
    vehicle_id INT PRIMARY KEY AUTO_INCREMENT,
    model VARCHAR(100) NOT NULL,
    availability BOOLEAN DEFAULT TRUE,
    mileage INT DEFAULT 0,
    fuel_level DECIMAL(5,2) CHECK (fuel_level BETWEEN 0 AND 100)
);

-- CUSTOMERS table
CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) UNIQUE NOT NULL
);

-- RENTALS table
CREATE TABLE rentals (
    rental_id INT PRIMARY KEY AUTO_INCREMENT,
    vehicle_id INT NOT NULL,
    customer_id INT NOT NULL,
    rental_date DATE NOT NULL,
    return_date DATE,
    CHECK (return_date IS NULL OR return_date > rental_date),
    FOREIGN KEY (vehicle_id) REFERENCES vehicles(vehicle_id),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- INVOICES table
CREATE TABLE invoices (
    invoice_id INT PRIMARY KEY AUTO_INCREMENT,
    rental_id INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (rental_id) REFERENCES rentals(rental_id)
);

-- SAMPLE DATA for testing
INSERT INTO vehicles (model, availability, mileage, fuel_level) VALUES
('Toyota Innova', TRUE, 50000, 80),
('Honda City', TRUE, 30000, 60),
('Suzuki Swift', TRUE, 20000, 90);

INSERT INTO customers (name, phone) VALUES
('John Doe', '9999999999'),
('Jane Smith', '8888888888'),
('Mark Taylor', '7777777777'),
('Sara Wilson', '6666666666');

-- Example rental transaction
START TRANSACTION;

INSERT INTO rentals (vehicle_id, customer_id, rental_date)
SELECT 1, 2, '2025-08-05'
FROM vehicles
WHERE vehicle_id = 1 AND availability = TRUE;

UPDATE vehicles SET availability = FALSE WHERE vehicle_id = 1;

COMMIT;

-- Return process
UPDATE vehicles
SET mileage = mileage + 120,
    fuel_level = 50,
    availability = TRUE
WHERE vehicle_id = 1;

UPDATE rentals
SET return_date = '2025-08-10'
WHERE rental_id = 1;

-- Delete old rentals
DELETE FROM rentals
WHERE return_date IS NOT NULL
  AND return_date < DATE_SUB(CURDATE(), INTERVAL 3 MONTH);

-- Transaction with SAVEPOINT & manual rollback example
START TRANSACTION;

INSERT INTO rentals (vehicle_id, customer_id, rental_date)
SELECT 2, 3, CURDATE()
FROM vehicles
WHERE vehicle_id = 2 AND availability = TRUE;

UPDATE vehicles SET availability = FALSE WHERE vehicle_id = 2;

SAVEPOINT pricing_point;

INSERT INTO invoices (rental_id, amount)
VALUES (LAST_INSERT_ID(), -500); -- invalid negative price

-- Check price
SELECT @last_amount := amount 
FROM invoices 
ORDER BY invoice_id DESC 
LIMIT 1;

-- If negative, rollback manually:
-- (Run this only if @last_amount < 0)
ROLLBACK TO pricing_point;

COMMIT;

-- Durability example
START TRANSACTION;

INSERT INTO rentals (vehicle_id, customer_id, rental_date)
SELECT 3, 4, CURDATE()
FROM vehicles
WHERE vehicle_id = 3 AND availability = TRUE;

UPDATE vehicles SET availability = FALSE WHERE vehicle_id = 3;

COMMIT;
