CREATE DATABASE hospital_db;
USE hospital_db;

CREATE TABLE departments (
    dept_id INT PRIMARY KEY AUTO_INCREMENT,
    dept_name VARCHAR(100) NOT NULL
);

-- Doctors Table

CREATE TABLE doctors (
    doctor_id INT PRIMARY KEY AUTO_INCREMENT,
    doctor_name VARCHAR(100) NOT NULL,
    specialization VARCHAR(100),
    dept_id INT,
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);

-- Patients Table
CREATE TABLE patients (
    patient_id INT PRIMARY KEY AUTO_INCREMENT,
    patient_name VARCHAR(100) NOT NULL,
    age INT NOT NULL CHECK (age BETWEEN 0 AND 120), -- CHECK constraint
    gender VARCHAR(10) NOT NULL
);

-- Appointments Table
CREATE TABLE appointments (
    appointment_id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    appointment_date DATE NOT NULL,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id) ON DELETE CASCADE,
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id)
);

INSERT INTO patients (patient_name, age, gender)
VALUES ('John Doe', 35, 'Male');

UPDATE doctors
SET specialization = 'Cardiologist', dept_id = 2
WHERE doctor_id = 1;

DELETE FROM patients WHERE patient_id = 1;
-- ON DELETE CASCADE ensures appointments are deleted automatically

START TRANSACTION;

SAVEPOINT before_delete;

DELETE FROM patients WHERE patient_id = 2;

-- If we change our mind
ROLLBACK TO before_delete;

COMMIT;

START TRANSACTION;

UPDATE doctors
SET specialization = 'Neurologist'
WHERE doctor_id = 1;

UPDATE appointments
SET appointment_date = '2025-08-10'
WHERE appointment_id = 3;

-- If any error occurs, rollback
ROLLBACK; 
-- Or if all good:
COMMIT;



