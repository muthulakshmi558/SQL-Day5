-- Create database
CREATE DATABASE loan_db;
USE loan_db;

-- Applicants Table
CREATE TABLE applicants (
    applicant_id INT PRIMARY KEY AUTO_INCREMENT,
    applicant_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    phone VARCHAR(20) NOT NULL
);

-- Loans Table
CREATE TABLE loans (
    loan_id INT PRIMARY KEY AUTO_INCREMENT,
    applicant_id INT NOT NULL,
    amount DECIMAL(12,2) NOT NULL CHECK (amount <= 1000000),
    status VARCHAR(50) NOT NULL, -- e.g., Pending, Verified, Approved, Disbursed
    FOREIGN KEY (applicant_id) REFERENCES applicants(applicant_id) ON DELETE CASCADE
);

-- Documents Table
CREATE TABLE documents (
    document_id INT PRIMARY KEY AUTO_INCREMENT,
    loan_id INT NOT NULL,
    doc_type VARCHAR(50) NOT NULL,
    verified BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (loan_id) REFERENCES loans(loan_id) ON DELETE CASCADE
);

-- Disbursements Table
CREATE TABLE disbursements (
    disbursement_id INT PRIMARY KEY AUTO_INCREMENT,
    loan_id INT NOT NULL,
    disbursed_amount DECIMAL(12,2) NOT NULL,
    disbursement_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (loan_id) REFERENCES loans(loan_id) ON DELETE CASCADE
);

INSERT INTO applicants (applicant_name, email, phone)
VALUES ('John Doe', 'john.doe@example.com', '9876543210');

INSERT INTO loans (applicant_id, amount, status)
VALUES (1, 500000, 'Pending');

UPDATE loans
SET status = 'Verified'
WHERE loan_id = 1;

UPDATE loans
SET status = 'Approved'
WHERE loan_id = 1;

UPDATE loans
SET status = 'Disbursed'
WHERE loan_id = 1;

DELETE FROM loans
WHERE status = 'Pending';

START TRANSACTION;

-- Verify loan
UPDATE loans
SET status = 'Verified'
WHERE loan_id = 1;

SAVEPOINT before_disbursement;

-- Disbursement attempt
INSERT INTO disbursements (loan_id, disbursed_amount)
VALUES (1, 500000);

-- If disbursement fails:
-- ROLLBACK TO before_disbursement;

COMMIT;

START TRANSACTION;

-- Step 1: Verify documents
UPDATE documents
SET verified = TRUE
WHERE loan_id = 1;

-- Step 2: Approve loan
UPDATE loans
SET status = 'Approved'
WHERE loan_id = 1;

-- Step 3: Disburse
INSERT INTO disbursements (loan_id, disbursed_amount)
VALUES (1, 500000);

-- If any step fails → rollback
-- ROLLBACK;

-- If all succeed
COMMIT;
