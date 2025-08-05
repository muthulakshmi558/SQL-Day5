CREATE DATABASE crm_sales_system;
USE crm_sales_system;

-- Leads Table
CREATE TABLE leads (
    lead_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) UNIQUE,
    email VARCHAR(100) UNIQUE,
    status ENUM('new', 'contacted', 'converted', 'lost') DEFAULT 'new',
    followup_count INT DEFAULT 0,
    CONSTRAINT chk_followup CHECK (followup_count <= 5)
);

-- Customers Table
CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) UNIQUE,
    email VARCHAR(100) UNIQUE
);

-- Sales Table
CREATE TABLE sales (
    sale_id INT PRIMARY KEY AUTO_INCREMENT,
    lead_id INT,
    customer_id INT,
    amount DECIMAL(10,2) NOT NULL,
    sale_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_sale_lead FOREIGN KEY (lead_id) REFERENCES leads(lead_id),
    CONSTRAINT fk_sale_customer FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- Follow-ups Table
CREATE TABLE followups (
    followup_id INT PRIMARY KEY AUTO_INCREMENT,
    lead_id INT NOT NULL,
    followup_date DATE NOT NULL,
    notes TEXT,
    CONSTRAINT fk_followup_lead FOREIGN KEY (lead_id) REFERENCES leads(lead_id)
);

INSERT INTO leads (name, phone, email)
VALUES ('John Smith', '9876543210', 'john@example.com');

UPDATE leads
SET status = 'converted'
WHERE lead_id = 1;

-- Drop FK
ALTER TABLE sales DROP FOREIGN KEY fk_sale_lead;

-- Re-add FK
ALTER TABLE sales
ADD CONSTRAINT fk_sale_lead FOREIGN KEY (lead_id) REFERENCES leads(lead_id);

START TRANSACTION;

-- Step 1: Insert Customer from Lead
INSERT INTO customers (name, phone, email)
SELECT name, phone, email
FROM leads
WHERE lead_id = 1;

SET @cust_id = LAST_INSERT_ID();

-- Step 2: Insert Sale
INSERT INTO sales (lead_id, customer_id, amount)
VALUES (1, @cust_id, 2500.00);

-- Step 3: Update Lead Status
UPDATE leads
SET status = 'converted'
WHERE lead_id = 1;

COMMIT;

