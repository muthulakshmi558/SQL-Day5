-- Create database
CREATE DATABASE school_db;
USE school_db;

-- Students Table
CREATE TABLE students (
    student_id INT PRIMARY KEY AUTO_INCREMENT,
    student_name VARCHAR(100) NOT NULL
);

-- Subjects Table
CREATE TABLE subjects (
    subject_id INT PRIMARY KEY AUTO_INCREMENT,
    subject_name VARCHAR(100) NOT NULL
);

-- Grades Table
CREATE TABLE grades (
    grade_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id INT NOT NULL,
    subject_id INT NOT NULL,
    grade INT CHECK (grade BETWEEN 0 AND 100),
    FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE CASCADE,
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id)
);

INSERT INTO students (student_name) VALUES ('Alice Johnson');
INSERT INTO subjects (subject_name) VALUES ('Mathematics');

INSERT INTO grades (student_id, subject_id, grade)
VALUES (1, 1, 85); -- FK ensures student & subject must exist

UPDATE grades
SET grade = 92
WHERE grade_id = 1;

-- Deleting student automatically removes their grades because of ON DELETE CASCADE
DELETE FROM students WHERE student_id = 1;

-- Drop old CHECK constraint (name might vary by DB engine)
ALTER TABLE grades DROP CHECK grades_chk_1;

-- Add new CHECK constraint
ALTER TABLE grades
ADD CONSTRAINT chk_grade_scale CHECK (grade BETWEEN 0 AND 150);

START TRANSACTION;

-- Insert new grades
INSERT INTO grades (student_id, subject_id, grade)
VALUES (2, 1, 88);

-- Update existing grade
UPDATE grades
SET grade = 95
WHERE grade_id = 3;

-- If any step fails, rollback
-- ROLLBACK;

-- If all succeed
COMMIT;

START TRANSACTION;

-- Insert new grades
INSERT INTO grades (student_id, subject_id, grade)
VALUES (2, 1, 88);

-- Update existing grade
UPDATE grades
SET grade = 95
WHERE grade_id = 3;

-- If any step fails, rollback
-- ROLLBACK;

-- If all succeed
COMMIT;
