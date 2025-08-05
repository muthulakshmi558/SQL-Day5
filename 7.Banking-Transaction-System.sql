CREATE DATABASE banking_system;
USE banking_system;

-- Customers Table
CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) UNIQUE,
    email VARCHAR(100)
);

-- Accounts Table
CREATE TABLE accounts (
    account_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    balance DECIMAL(15,2) NOT NULL,
    status ENUM('active', 'closed') DEFAULT 'active',
    CONSTRAINT fk_customer FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    CONSTRAINT chk_balance CHECK (balance >= 0)
);

-- Transactions Table
CREATE TABLE transactions (
    transaction_id INT PRIMARY KEY AUTO_INCREMENT,
    account_id INT NOT NULL,
    amount DECIMAL(15,2) NOT NULL,
    type ENUM('credit', 'debit') NOT NULL,
    transaction_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_account FOREIGN KEY (account_id) REFERENCES accounts(account_id)
);

INSERT INTO customers (name, phone, email)
VALUES ('Alice', '9876543210', 'alice@example.com');

INSERT INTO accounts (customer_id, balance)
VALUES (1, 10000.00);

-- Debit 2000
UPDATE accounts
SET balance = balance - 2000
WHERE account_id = 1;

INSERT INTO transactions (account_id, amount, type)
VALUES (1, 2000, 'debit');

-- Credit 3000
UPDATE accounts
SET balance = balance + 3000
WHERE account_id = 1;

INSERT INTO transactions (account_id, amount, type)
VALUES (1, 3000, 'credit');

DELETE FROM accounts
WHERE status = 'closed';

ALTER TABLE accounts DROP FOREIGN KEY fk_customer;

START TRANSACTION;

-- Debit from Sender (Account 1)
UPDATE accounts
SET balance = balance - 500
WHERE account_id = 1;

-- Credit to Receiver (Account 2)
UPDATE accounts
SET balance = balance + 500
WHERE account_id = 2;

-- If everything is fine
COMMIT;

SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;
START TRANSACTION;
SELECT balance FROM accounts WHERE account_id = 1;
-- Pause here (simulate delay)

START TRANSACTION;
UPDATE accounts SET balance = balance - 200 WHERE account_id = 1;
COMMIT;

-- Check if balance changed after Session 2 committed
SELECT balance FROM accounts WHERE account_id = 1;
COMMIT;
