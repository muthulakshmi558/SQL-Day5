-- Create database
CREATE DATABASE online_course_db;
USE online_course_db;

-- Students Table
CREATE TABLE students (
    student_id INT PRIMARY KEY AUTO_INCREMENT,
    student_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL
);

-- Courses Table
CREATE TABLE courses (
    course_id INT PRIMARY KEY AUTO_INCREMENT,
    course_name VARCHAR(100) NOT NULL,
    seats_available INT NOT NULL
);

-- Enrollments Table
CREATE TABLE enrollments (
    enrollment_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id INT NOT NULL,
    course_id INT NOT NULL,
    grade INT CHECK (grade BETWEEN 0 AND 100), -- grade scale
    FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES courses(course_id)
);

INSERT INTO students (student_name, email)
VALUES ('Alice Johnson', 'alice@example.com');

INSERT INTO courses (course_name, seats_available)
VALUES ('Database Systems', 3);

INSERT INTO enrollments (student_id, course_id, grade)
VALUES (1, 1, 85); -- will fail if student or course doesn't exist

UPDATE courses
SET seats_available = seats_available - 1
WHERE course_id = 1 AND seats_available > 0;

DELETE FROM students WHERE student_id = 1;
-- All their enrollments are deleted automatically

-- Drop old CHECK constraint (MySQL 8+ syntax, name may differ by DB)
ALTER TABLE enrollments DROP CHECK enrollments_chk_1;

-- Recreate new constraint
ALTER TABLE enrollments
ADD CONSTRAINT chk_grade CHECK (grade BETWEEN 0 AND 10);

START TRANSACTION;

-- Bulk enroll
INSERT INTO enrollments (student_id, course_id, grade)
VALUES (2, 1, 90);

UPDATE courses
SET seats_available = seats_available - 1
WHERE course_id = 1 AND seats_available > 0;

-- If everything works
COMMIT;

-- If any step fails
-- ROLLBACK;

START TRANSACTION;

-- Try enrolling a non-existent student (will fail due to FK)
INSERT INTO enrollments (student_id, course_id, grade)
VALUES (999, 1, 80);

-- This seat update will not be committed if enrollment fails
UPDATE courses
SET seats_available = seats_available - 1
WHERE course_id = 1 AND seats_available > 0;

-- If any error occurs, rollback to maintain consistency
ROLLBACK;

COMMIT; -- Only commit if both statements succeed
