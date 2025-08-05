-- Create database
CREATE DATABASE flight_db;
USE flight_db;

-- Flights Table
CREATE TABLE flights (
    flight_id INT PRIMARY KEY AUTO_INCREMENT,
    flight_number VARCHAR(20) NOT NULL,
    flight_date DATE NOT NULL CHECK (flight_date >= CURRENT_DATE),
    status VARCHAR(50) NOT NULL,
    total_seats INT NOT NULL,
    available_seats INT NOT NULL
);

-- Passengers Table
CREATE TABLE passengers (
    passenger_id INT PRIMARY KEY AUTO_INCREMENT,
    passenger_name VARCHAR(100) NOT NULL,
    passport_no VARCHAR(50) UNIQUE NOT NULL
);

-- Tickets Table
CREATE TABLE tickets (
    ticket_id INT PRIMARY KEY AUTO_INCREMENT,
    passenger_id INT NOT NULL,
    flight_id INT NOT NULL,
    seat_no VARCHAR(10) NOT NULL,
    booking_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (passenger_id) REFERENCES passengers(passenger_id),
    FOREIGN KEY (flight_id) REFERENCES flights(flight_id)
);

-- Payments Table
CREATE TABLE payments (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    ticket_id INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    payment_status VARCHAR(20) NOT NULL,
    payment_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (ticket_id) REFERENCES tickets(ticket_id)
);

INSERT INTO passengers (passenger_name, passport_no)
VALUES ('John Smith', 'P1234567');

INSERT INTO flights (flight_number, flight_date, status, total_seats, available_seats)
VALUES ('AI202', '2025-08-15', 'Scheduled', 180, 180);

INSERT INTO tickets (passenger_id, flight_id, seat_no)
VALUES (1, 1, '12A');

UPDATE flights
SET status = 'Boarding', available_seats = available_seats - 1
WHERE flight_id = 1 AND available_seats > 0;

DELETE t
FROM tickets t
LEFT JOIN payments p ON t.ticket_id = p.ticket_id
WHERE p.ticket_id IS NULL 
  AND t.booking_date < DATE_SUB(CURDATE(), INTERVAL 1 DAY);


-- Drop NOT NULL
ALTER TABLE tickets MODIFY seat_no VARCHAR(10) NULL;

-- Recreate NOT NULL
ALTER TABLE tickets MODIFY seat_no VARCHAR(10) NOT NULL;

START TRANSACTION;

-- Insert ticket
INSERT INTO tickets (passenger_id, flight_id, seat_no)
VALUES (1, 1, '14B');

-- Insert payment
INSERT INTO payments (ticket_id, amount, payment_status)
VALUES (LAST_INSERT_ID(), 5500.00, 'Success');

-- If payment fails → ROLLBACK
-- ROLLBACK;

-- If all good
COMMIT;
