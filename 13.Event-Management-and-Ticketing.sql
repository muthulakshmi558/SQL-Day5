-- Create database
CREATE DATABASE event_db;
USE event_db;

-- Events Table
CREATE TABLE events (
    event_id INT PRIMARY KEY AUTO_INCREMENT,
    event_title VARCHAR(150) UNIQUE NOT NULL,
    event_date DATE NOT NULL,
    age_restriction INT CHECK (age_restriction >= 18) -- Age restriction
);

-- Attendees Table
CREATE TABLE attendees (
    attendee_id INT PRIMARY KEY AUTO_INCREMENT,
    attendee_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL
);

-- Tickets Table
CREATE TABLE tickets (
    ticket_id INT PRIMARY KEY AUTO_INCREMENT,
    event_id INT NOT NULL,
    attendee_id INT NOT NULL,
    ticket_type VARCHAR(50) NOT NULL,
    FOREIGN KEY (event_id) REFERENCES events(event_id) ON DELETE CASCADE,
    FOREIGN KEY (attendee_id) REFERENCES attendees(attendee_id)
);

INSERT INTO attendees (attendee_name, email)
VALUES ('Alice Johnson', 'alice@example.com');

INSERT INTO events (event_title, event_date, age_restriction)
VALUES ('Music Festival', '2025-09-20', 18);

INSERT INTO tickets (event_id, attendee_id, ticket_type)
VALUES (1, 1, 'VIP');

-- Change ticket type
UPDATE tickets
SET ticket_type = 'Standard'
WHERE ticket_id = 1;

-- Change event date
UPDATE events
SET event_date = '2025-10-05'
WHERE event_id = 1;

DELETE FROM events
WHERE event_date < CURDATE();
-- ON DELETE CASCADE in tickets table removes related tickets automatically

-- Drop UNIQUE constraint
ALTER TABLE events DROP INDEX event_title;

-- Recreate UNIQUE constraint
ALTER TABLE events ADD CONSTRAINT unique_event_title UNIQUE (event_title);

START TRANSACTION;

INSERT INTO attendees (attendee_name, email)
VALUES ('John Smith', 'john.smith@example.com');

INSERT INTO tickets (event_id, attendee_id, ticket_type)
VALUES (1, LAST_INSERT_ID(), 'VIP');

-- Try inserting duplicate email (will fail if UNIQUE constraint hit)
INSERT INTO attendees (attendee_name, email)
VALUES ('Duplicate User', 'john.smith@example.com');

-- If error → rollback
-- ROLLBACK;

-- If all good
COMMIT;
