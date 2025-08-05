CREATE DATABASE hotel_management;
USE hotel_management;

-- Guests Table
CREATE TABLE guests (
    guest_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) NOT NULL UNIQUE,
    email VARCHAR(100)
);

-- Rooms Table
CREATE TABLE rooms (
    room_id INT PRIMARY KEY AUTO_INCREMENT,
    room_number VARCHAR(10) NOT NULL UNIQUE,
    room_capacity INT NOT NULL,
    status ENUM('available', 'occupied') DEFAULT 'available'
);

-- Bookings Table
CREATE TABLE bookings (
    booking_id INT PRIMARY KEY AUTO_INCREMENT,
    guest_id INT NOT NULL,
    room_id INT NOT NULL,
    check_in DATE NOT NULL,
    check_out DATE NOT NULL,
    number_of_guests INT NOT NULL,
    CONSTRAINT fk_guest FOREIGN KEY (guest_id) REFERENCES guests(guest_id),
    CONSTRAINT fk_room FOREIGN KEY (room_id) REFERENCES rooms(room_id),
    CONSTRAINT chk_capacity CHECK (number_of_guests <= room_capacity)
);

-- Payments Table
CREATE TABLE payments (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    booking_id INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    payment_date DATE NOT NULL,
    status ENUM('success', 'failed') NOT NULL,
    CONSTRAINT fk_booking FOREIGN KEY (booking_id) REFERENCES bookings(booking_id) ON DELETE CASCADE
);

INSERT INTO guests (name, phone, email)
VALUES ('John Doe', '9876543210', 'john@example.com');

-- On Check-in
UPDATE rooms
SET status = 'occupied'
WHERE room_id = 1;

-- On Check-out
UPDATE rooms
SET status = 'available'
WHERE room_id = 1;

-- This will automatically delete payment(s) for this booking
DELETE FROM bookings WHERE booking_id = 1;


ALTER TABLE bookings
ADD CONSTRAINT chk_min_stay CHECK (DATEDIFF(check_out, check_in) >= 2);

ALTER TABLE bookings
DROP CONSTRAINT chk_min_stay;

ALTER TABLE bookings
ADD CONSTRAINT chk_min_stay CHECK (DATEDIFF(check_out, check_in) >= 3);

ALTER TABLE bookings
DROP CONSTRAINT chk_min_stay;

START TRANSACTION;

-- Step 1: Insert Booking
INSERT INTO bookings (guest_id, room_id, check_in, check_out, number_of_guests)
VALUES (1, 2, '2025-08-10', '2025-08-12', 2);

SET @last_booking_id = LAST_INSERT_ID();

-- Step 2: Insert Payment
INSERT INTO payments (booking_id, amount, payment_date, status)
VALUES (@last_booking_id, 5000.00, CURDATE(), 'success');



