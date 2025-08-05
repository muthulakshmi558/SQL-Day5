-- Create database
CREATE DATABASE library_db;
USE library_db;

-- Books Table
CREATE TABLE books (
    book_id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(200) NOT NULL,
    isbn VARCHAR(20) UNIQUE NOT NULL,
    stock INT NOT NULL
);

-- Members Table
CREATE TABLE members (
    member_id INT PRIMARY KEY AUTO_INCREMENT,
    member_name VARCHAR(100) NOT NULL
);

-- Loans Table
CREATE TABLE loans (
    loan_id INT PRIMARY KEY AUTO_INCREMENT,
    member_id INT NOT NULL,
    book_id INT NOT NULL,
    loan_date DATE NOT NULL,
    return_date DATE,
    FOREIGN KEY (member_id) REFERENCES members(member_id),
    FOREIGN KEY (book_id) REFERENCES books(book_id)
    -- Max 3 active loans per member constraint handled via CHECK
);

INSERT INTO books (title, isbn, stock)
VALUES ('The Great Gatsby', '9780743273565', 5);

UPDATE books
SET stock = stock - 1
WHERE book_id = 1 AND stock > 0;

DELETE FROM loans
WHERE loan_id = 1;

DELIMITER $$

CREATE TRIGGER check_max_loans
BEFORE INSERT ON loans
FOR EACH ROW
BEGIN
    DECLARE active_loans INT;
    SELECT COUNT(*) INTO active_loans
    FROM loans
    WHERE member_id = NEW.member_id AND return_date IS NULL;

    IF active_loans >= 3 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Member already has maximum number of active loans';
    END IF;
END $$

DELIMITER ;

-- Disable trigger
DROP TRIGGER check_max_loans;

-- Perform updates that would normally break the rule
UPDATE loans SET return_date = NULL WHERE loan_id = 2;

-- Re-enable trigger (recreate it)
-- (Re-use the CREATE TRIGGER code above)
START TRANSACTION;

-- Check stock before inserting loan
SELECT stock FROM books WHERE book_id = 1;

-- Try to insert loan
INSERT INTO loans (member_id, book_id, loan_date)
VALUES (1, 1, CURDATE());

-- Update stock
UPDATE books
SET stock = stock - 1
WHERE book_id = 1 AND stock > 0;

-- If stock becomes negative, rollback
SELECT stock FROM books WHERE book_id = 1;
-- (Check in application logic; if < 0, do ROLLBACK)

COMMIT;
