CREATE DATABASE subscription_billing_system;
USE subscription_billing_system;

-- Users Table
CREATE TABLE users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL
);

-- Plans Table
CREATE TABLE plans (
    plan_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    duration_days INT NOT NULL,
    expiry_date DATE
);

-- Subscriptions Table
CREATE TABLE subscriptions (
    subscription_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    plan_id INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    CONSTRAINT fk_subscription_user FOREIGN KEY (user_id) REFERENCES users(user_id),
    CONSTRAINT fk_subscription_plan FOREIGN KEY (plan_id) REFERENCES plans(plan_id),
    CONSTRAINT chk_dates CHECK (start_date < end_date)
);

-- Payments Table
CREATE TABLE payments (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    subscription_id INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    payment_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    status ENUM('success','failed') NOT NULL,
    CONSTRAINT fk_payment_subscription FOREIGN KEY (subscription_id) REFERENCES subscriptions(subscription_id)
);

INSERT INTO subscriptions (user_id, plan_id, start_date, end_date)
VALUES (1, 2, '2025-08-01', '2026-08-01');

UPDATE subscriptions
SET start_date = '2026-08-02',
    end_date = '2027-08-01'
WHERE subscription_id = 1;

DELETE FROM plans
WHERE expiry_date < CURDATE();

START TRANSACTION;

SAVEPOINT before_renewal;

UPDATE subscriptions
SET start_date = '2026-08-02',
    end_date = '2027-08-01'
WHERE subscription_id = 1;

-- If something goes wrong
-- ROLLBACK TO before_renewal;

COMMIT;

START TRANSACTION;

UPDATE subscriptions
SET end_date = DATE_ADD(end_date, INTERVAL 1 YEAR)
WHERE subscription_id = 1;

COMMIT; -- flushes to disk before disconnect
