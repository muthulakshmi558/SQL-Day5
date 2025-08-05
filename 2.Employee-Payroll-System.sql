-- Create database
CREATE DATABASE payroll_db;
USE payroll_db;

-- Departments Table
CREATE TABLE departments (
    dept_id INT PRIMARY KEY AUTO_INCREMENT,
    dept_name VARCHAR(100) NOT NULL
);

-- Employees Table
CREATE TABLE employees (
    employee_id INT PRIMARY KEY AUTO_INCREMENT,
    emp_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    dept_id INT NOT NULL,
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);

-- Salaries Table
CREATE TABLE salaries (
    salary_id INT PRIMARY KEY AUTO_INCREMENT,
    employee_id INT NOT NULL,
    salary_amount DECIMAL(10,2) CHECK (salary_amount > 10000),
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id)
);

INSERT INTO departments (dept_name)
VALUES ('HR'), ('IT'), ('Finance');

INSERT INTO employees (emp_name, email, dept_id)
VALUES ('John Smith', 'john.smith@example.com', 2);

UPDATE salaries
SET salary_amount = salary_amount + 5000
WHERE employee_id = 1;

DELETE FROM employees WHERE employee_id = 1;
-- Will also remove salary record if you add ON DELETE CASCADE in salaries table

-- Modify column length
ALTER TABLE employees MODIFY email VARCHAR(200) UNIQUE NOT NULL;

-- Drop unique constraint (MySQL 8+)
ALTER TABLE employees DROP INDEX email;

START TRANSACTION;

-- First bonus insert
INSERT INTO salaries (employee_id, salary_amount)
VALUES (2, 20000);

SAVEPOINT after_first_bonus;

-- Second bonus insert (this one fails if employee_id doesn’t exist)
INSERT INTO salaries (employee_id, salary_amount)
VALUES (999, 25000); -- will cause FK error

-- Rollback to before the failed insert
ROLLBACK TO after_first_bonus;

COMMIT;

