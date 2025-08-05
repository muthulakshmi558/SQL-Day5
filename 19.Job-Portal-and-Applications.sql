-- Create database
CREATE DATABASE job_portal_db;
USE job_portal_db;

-- Recruiters Table
CREATE TABLE recruiters (
    recruiter_id INT PRIMARY KEY AUTO_INCREMENT,
    recruiter_name VARCHAR(100) NOT NULL,
    company_name VARCHAR(150) NOT NULL
);

-- Jobs Table
CREATE TABLE jobs (
    job_id INT PRIMARY KEY AUTO_INCREMENT,
    recruiter_id INT NOT NULL,
    job_title VARCHAR(150) NOT NULL,
    deadline DATE NOT NULL,
    FOREIGN KEY (recruiter_id) REFERENCES recruiters(recruiter_id) ON DELETE CASCADE
);

-- Applicants Table
CREATE TABLE applicants (
    applicant_id INT PRIMARY KEY AUTO_INCREMENT,
    applicant_name VARCHAR(100) NOT NULL,
    experience INT CHECK (experience >= 0)
);

-- Applications Table
CREATE TABLE applications (
    application_id INT PRIMARY KEY AUTO_INCREMENT,
    job_id INT NOT NULL,
    applicant_id INT NOT NULL,
    status VARCHAR(50) DEFAULT 'Applied',
    UNIQUE (job_id, applicant_id), -- Prevent duplicates
    FOREIGN KEY (job_id) REFERENCES jobs(job_id) ON DELETE CASCADE,
    FOREIGN KEY (applicant_id) REFERENCES applicants(applicant_id) ON DELETE CASCADE
);

INSERT INTO recruiters (recruiter_name, company_name)
VALUES ('Alice HR', 'TechCorp');

INSERT INTO jobs (recruiter_id, job_title, deadline)
VALUES (1, 'Software Engineer', '2025-08-31');

INSERT INTO applicants (applicant_name, experience)
VALUES ('John Doe', 3);

INSERT INTO applications (job_id, applicant_id)
VALUES (1, 1); -- Will fail if same job+user already exists

UPDATE applications
SET status = 'Interview'
WHERE application_id = 1;

UPDATE applications
SET status = 'Rejected'
WHERE application_id = 1;

DELETE a
FROM applications a
JOIN jobs j ON a.job_id = j.job_id
WHERE j.deadline < CURDATE();

-- Drop old constraint
ALTER TABLE applicants DROP CHECK applicants_chk_1;

-- Add new constraint
ALTER TABLE applicants
ADD CONSTRAINT chk_experience_min CHECK (experience >= 1);

START TRANSACTION;

-- Step 1: Post new job
INSERT INTO jobs (recruiter_id, job_title, deadline)
VALUES (1, 'Data Analyst', '2025-09-15');

-- Step 2: Notify applicants (example: inserting into a notification table)
-- Assuming we have a notifications table
-- INSERT INTO notifications (applicant_id, message)
-- VALUES (1, 'New job posted: Data Analyst');

-- If any fails:
-- ROLLBACK;

-- If all good:
COMMIT;
