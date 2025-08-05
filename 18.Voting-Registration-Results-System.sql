-- Step 1: Create Database
CREATE DATABASE voting_system_db;
USE voting_system_db;

-- Step 2: Create Tables

-- Voters table
CREATE TABLE voters (
    voter_id INT PRIMARY KEY AUTO_INCREMENT,
    voter_uid VARCHAR(20) UNIQUE NOT NULL,  -- Unique ID for voter
    name VARCHAR(100) NOT NULL,
    age INT CHECK (age >= 18),
    has_voted BOOLEAN DEFAULT FALSE
);

-- Elections table
CREATE TABLE elections (
    election_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    is_test_mode BOOLEAN DEFAULT FALSE
);

-- Candidates table
CREATE TABLE candidates (
    candidate_id INT PRIMARY KEY AUTO_INCREMENT,
    election_id INT NOT NULL,
    name VARCHAR(100) NOT NULL,
    FOREIGN KEY (election_id) REFERENCES elections(election_id) ON DELETE CASCADE
);

-- Votes table
CREATE TABLE votes (
    vote_id INT PRIMARY KEY AUTO_INCREMENT,
    voter_id INT NOT NULL,
    election_id INT NOT NULL,
    candidate_id INT NOT NULL,
    vote_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (voter_id) REFERENCES voters(voter_id) ON DELETE CASCADE,
    FOREIGN KEY (election_id) REFERENCES elections(election_id) ON DELETE CASCADE,
    FOREIGN KEY (candidate_id) REFERENCES candidates(candidate_id) ON DELETE CASCADE
);

-- Step 3: Sample Data
INSERT INTO voters (voter_uid, name, age) VALUES
('UID123', 'John Doe', 25),
('UID124', 'Jane Smith', 30);

INSERT INTO elections (name, is_test_mode) VALUES
('General Election 2025', FALSE),
('Test Election', TRUE);

INSERT INTO candidates (election_id, name) VALUES
(1, 'Alice'),
(1, 'Bob'),
(2, 'Test Candidate 1');

-- Step 4: Transaction for Casting a Vote
START TRANSACTION;

-- 1. Insert the vote
INSERT INTO votes (voter_id, election_id, candidate_id)
SELECT v.voter_id, 1, 1
FROM voters v
WHERE v.voter_uid = 'UID123'
  AND (v.has_voted = FALSE OR EXISTS (
      SELECT 1 FROM elections e WHERE e.election_id = 1 AND e.is_test_mode = TRUE
  ));

-- 2. Update vote status (only if not test mode)
UPDATE voters
SET has_voted = TRUE
WHERE voter_uid = 'UID123'
  AND EXISTS (
      SELECT 1 FROM elections e WHERE e.election_id = 1 AND e.is_test_mode = FALSE
  );

-- 3. Insert confirmation log (example logging table)
CREATE TABLE IF NOT EXISTS vote_logs (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    voter_id INT,
    message VARCHAR(255),
    log_time DATETIME DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO vote_logs (voter_id, message)
SELECT v.voter_id, CONCAT('Vote cast in election ID 1 at ', NOW())
FROM voters v
WHERE v.voter_uid = 'UID123';

COMMIT;

-- Step 5: Delete invalid votes via cascade
-- (Example: deleting a candidate will auto-remove votes)
DELETE FROM candidates WHERE candidate_id = 3;

-- Step 6: Modify constraints to allow re-voting in test mode
-- Already handled via transaction logic (has_voted not set TRUE for test mode)


