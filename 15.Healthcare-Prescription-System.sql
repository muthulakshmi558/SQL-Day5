-- Step 1: Create Database
CREATE DATABASE healthcare_db;
USE healthcare_db;

-- Step 2: Create Tables

-- Doctors table
CREATE TABLE doctors (
    doctor_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    specialty VARCHAR(100) NOT NULL
);

-- Patients table
CREATE TABLE patients (
    patient_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) UNIQUE NOT NULL
);

-- Medications table
CREATE TABLE medications (
    medication_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    stock INT NOT NULL CHECK (stock >= 0)
);

-- Prescriptions table
CREATE TABLE prescriptions (
    prescription_id INT PRIMARY KEY AUTO_INCREMENT,
    doctor_id INT NOT NULL,
    patient_id INT NOT NULL,
    medication_id INT, -- Will modify/drop NOT NULL later
    dosage INT CHECK (dosage >= 1 AND dosage <= 5),
    date_prescribed DATE NOT NULL,
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id),
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    FOREIGN KEY (medication_id) REFERENCES medications(medication_id)
);

-- Step 3: Sample Data
INSERT INTO doctors (name, specialty) VALUES
('Dr. Smith', 'Cardiology'),
('Dr. Taylor', 'Neurology');

INSERT INTO patients (name, phone) VALUES
('John Doe', '9999999999'),
('Jane Smith', '8888888888');

INSERT INTO medications (name, stock) VALUES
('Paracetamol', 100),
('Amoxicillin', 50);

-- Step 4: Full Prescription Process in Transaction
START TRANSACTION;

-- Insert prescription with dosage constraint
INSERT INTO prescriptions (doctor_id, patient_id, medication_id, dosage, date_prescribed)
SELECT 1, 1, 1, 3, CURDATE()
FROM medications
WHERE medication_id = 1 AND stock > 0;

-- Update medication stock
UPDATE medications
SET stock = stock - 1
WHERE medication_id = 1;

COMMIT;

-- Step 5: Delete prescriptions after 6 months
DELETE FROM prescriptions
WHERE date_prescribed < DATE_SUB(CURDATE(), INTERVAL 6 MONTH);

-- Step 6: Modify & Drop NOT NULL on optional medication
ALTER TABLE prescriptions MODIFY medication_id INT NULL;

-- Optional: drop medication_id constraint if needed
-- ALTER TABLE prescriptions DROP FOREIGN KEY prescriptions_ibfk_3;

