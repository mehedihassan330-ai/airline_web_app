-- ১. ডাটাবেস তৈরি ও সিলেক্ট করা
DROP DATABASE IF EXISTS airline_reservation;
CREATE DATABASE airline_reservation;
USE airline_reservation;

-- ২. AIRPORT টেবিল
CREATE TABLE AIRPORT (
    airport_id INT AUTO_INCREMENT PRIMARY KEY,
    airport_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    country VARCHAR(50) NOT NULL,
    airport_code CHAR(3) NOT NULL UNIQUE
);

-- ৩. AIRCRAFT টেবিল
CREATE TABLE AIRCRAFT (
    aircraft_id INT AUTO_INCREMENT PRIMARY KEY,
    model VARCHAR(50) NOT NULL,
    manufacturer VARCHAR(50) NOT NULL,
    seating_capacity INT NOT NULL CHECK (seating_capacity > 0),
    maintenance_status ENUM('Active', 'Maintenance', 'Retired') NOT NULL DEFAULT 'Active'
);

-- ৪. FLIGHT টেবিল
CREATE TABLE FLIGHT (
    flight_id INT PRIMARY KEY,
    flight_number VARCHAR(10) NOT NULL UNIQUE,
    departure_airport_id INT NOT NULL,
    arrival_airport_id INT NOT NULL,
    aircraft_id INT NOT NULL,
    departure_time DATETIME NOT NULL,
    arrival_time DATETIME NOT NULL,
    flight_status ENUM('Scheduled', 'Delayed', 'Cancelled', 'Completed') NOT NULL DEFAULT 'Scheduled',
    CONSTRAINT fk_dep_airport FOREIGN KEY (departure_airport_id) REFERENCES AIRPORT(airport_id),
    CONSTRAINT fk_arr_airport FOREIGN KEY (arrival_airport_id) REFERENCES AIRPORT(airport_id),
    CONSTRAINT fk_flight_aircraft FOREIGN KEY (aircraft_id) REFERENCES AIRCRAFT(aircraft_id),
    CONSTRAINT chk_different_airports CHECK (departure_airport_id <> arrival_airport_id),
    CONSTRAINT chk_flight_time CHECK (arrival_time > departure_time)
);

-- ৫. PASSENGER টেবিল
CREATE TABLE PASSENGER (
    passenger_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    passport_number VARCHAR(20) NOT NULL UNIQUE,
    nationality VARCHAR(50) NOT NULL DEFAULT 'Bangladeshi',
    phone_number VARCHAR(20) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE
);

-- ৬. BOOKING টেবিল
CREATE TABLE BOOKING (
    booking_id INT AUTO_INCREMENT PRIMARY KEY,
    passenger_id INT NOT NULL,
    flight_id INT NOT NULL,
    booking_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    seat_number VARCHAR(5) NOT NULL,
    travel_class ENUM('Economy', 'Business', 'First') NOT NULL DEFAULT 'Economy',
    booking_status ENUM('Confirmed', 'Pending', 'Cancelled') NOT NULL DEFAULT 'Pending',
    CONSTRAINT fk_booking_passenger FOREIGN KEY (passenger_id) REFERENCES PASSENGER(passenger_id),
    CONSTRAINT fk_booking_flight FOREIGN KEY (flight_id) REFERENCES FLIGHT(flight_id)
);

-- ৭. CREW_MEMBER টেবিল
CREATE TABLE CREW_MEMBER (
    crew_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    position ENUM('Pilot', 'Co-Pilot', 'Flight Attendant', 'Engineer') NOT NULL,
    license_number VARCHAR(30) NOT NULL UNIQUE,
    employment_status ENUM('Active', 'On Leave', 'Inactive') NOT NULL DEFAULT 'Active'
);

-- ৮. FLIGHT_CREW টেবিল (M:N Relationship সমাধানের জন্য)
CREATE TABLE FLIGHT_CREW (
    flight_id INT NOT NULL,
    crew_id INT NOT NULL,
    assigned_role VARCHAR(50) NOT NULL,
    duty_hours DECIMAL(4,1) NOT NULL CHECK (duty_hours > 0),
    PRIMARY KEY (flight_id, crew_id),
    CONSTRAINT fk_fc_flight FOREIGN KEY (flight_id) REFERENCES FLIGHT(flight_id) ON DELETE CASCADE,
    CONSTRAINT fk_fc_crew FOREIGN KEY (crew_id) REFERENCES CREW_MEMBER(crew_id) ON DELETE CASCADE
);

-- ৯. PAYMENT টেবিল
CREATE TABLE PAYMENT (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    booking_id INT NOT NULL UNIQUE,
    amount DECIMAL(10,2) NOT NULL CHECK (amount >= 0),
    tax DECIMAL(10,2) NOT NULL DEFAULT 0.00 CHECK (tax >= 0),
    discount DECIMAL(10,2) NOT NULL DEFAULT 0.00 CHECK (discount >= 0),
    final_amount DECIMAL(10,2) NOT NULL,
    payment_method ENUM('Credit Card', 'Debit Card', 'Mobile Banking', 'Cash') NOT NULL,
    payment_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    payment_status ENUM('Paid', 'Pending', 'Refunded') NOT NULL DEFAULT 'Pending',
    CONSTRAINT fk_payment_booking FOREIGN KEY (booking_id) REFERENCES BOOKING(booking_id)
);

-- ১০. BOOKING_LOG টেবিল (Deleted বুকিংয়ের হিস্ট্রি রাখার জন্য)
CREATE TABLE BOOKING_LOG (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    booking_id INT NOT NULL,
    passenger_id INT NOT NULL,
    flight_id INT NOT NULL,
    booking_date DATETIME NOT NULL,
    seat_number VARCHAR(5) NOT NULL,
    travel_class VARCHAR(20) NOT NULL,
    booking_status VARCHAR(20) NOT NULL,
    deleted_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ১১. USERS টেবিল (Task 6 Web App Authentication-এর জন্য)
CREATE TABLE USERS (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ==========================================
-- SAMPLE DATA INSERTION
-- ==========================================

INSERT INTO AIRPORT (airport_name, city, country, airport_code) VALUES
('Hazrat Shahjalal International Airport', 'Dhaka', 'Bangladesh', 'DAC'),
('Shah Amanat International Airport', 'Chattogram', 'Bangladesh', 'CGP'),
('Osmani International Airport', 'Sylhet', 'Bangladesh', 'ZYL'),
('Dubai International Airport', 'Dubai', 'UAE', 'DXB'),
('Singapore Changi Airport', 'Singapore', 'Singapore', 'SIN');

INSERT INTO AIRCRAFT (model, manufacturer, seating_capacity, maintenance_status) VALUES
('Boeing 737-800', 'Boeing', 162, 'Active'),
('Boeing 787-9 Dreamliner', 'Boeing', 298, 'Active'),
('Airbus A320neo', 'Airbus', 180, 'Active'),
('Boeing 777-300ER', 'Boeing', 396, 'Active'),
('Dash 8-Q400', 'De Havilland', 74, 'Maintenance');

INSERT INTO FLIGHT (flight_id, flight_number, departure_airport_id, arrival_airport_id, aircraft_id, departure_time, arrival_time, flight_status) VALUES
(101, 'BG101', 1, 4, 2, '2026-12-05 08:00:00', '2026-12-05 11:30:00', 'Scheduled'),
(102, 'BG102', 1, 2, 1, '2026-12-05 10:00:00', '2026-12-05 10:55:00', 'Delayed'),
(103, 'BG103', 2, 4, 4, '2026-12-06 14:00:00', '2026-12-06 17:45:00', 'Scheduled'),
(104, 'BG104', 1, 5, 4, '2026-12-07 23:00:00', '2026-12-08 05:15:00', 'Delayed'),
(105, 'BG105', 3, 1, 3, '2026-12-08 16:00:00', '2026-12-08 16:50:00', 'Completed');

INSERT INTO PASSENGER (full_name, passport_number, nationality, phone_number, email) VALUES
('Tariqur Rahman', 'BD100201', 'Bangladeshi', '+8801711000001', 'tariq.rahman@example.com'),
('Sadia Rahman', 'BD100202', 'Bangladeshi', '+8801711000002', 'sadia.rahman@example.com'),
('Tanvir Ahmed', 'BD100203', 'Bangladeshi', '+8801711000003', 'tanvir.ahmed@example.com'),
('John Miller', 'US998877', 'American', '+12025550143', 'john.miller@example.com'),
('Farhana Yasmin', 'BD100205', 'Bangladeshi', '+8801711000005', 'farhana.yasmin@example.com');

INSERT INTO BOOKING (passenger_id, flight_id, booking_date, seat_number, travel_class, booking_status) VALUES
(1, 101, '2026-11-25 10:15:00', '12A', 'Business', 'Confirmed'),
(2, 101, '2026-11-25 10:20:00', '12B', 'Business', 'Confirmed'),
(3, 102, '2026-11-26 14:00:00', '05C', 'Economy', 'Cancelled'),
(1, 104, '2026-11-27 09:30:00', '02A', 'First', 'Confirmed'),
(4, 103, '2026-11-28 18:45:00', '21F', 'Economy', 'Confirmed'),
(5, 105, '2026-11-29 11:10:00', '14D', 'Economy', 'Pending');

INSERT INTO CREW_MEMBER (name, position, license_number, employment_status) VALUES
('Capt. Mahmudul Hasan', 'Pilot', 'ATPL-9012', 'Active'),
('FO Nayeem Islam', 'Co-Pilot', 'CPL-4521', 'Active'),
('Maliha Chowdhury', 'Flight Attendant', 'FA-3310', 'Active');

INSERT INTO FLIGHT_CREW (flight_id, crew_id, assigned_role, duty_hours) VALUES
(101, 1, 'Captain', 5.5),
(101, 2, 'First Officer', 5.5),
(101, 3, 'Cabin Lead', 6.0);

INSERT INTO PAYMENT (booking_id, amount, tax, discount, final_amount, payment_method, payment_date, payment_status) VALUES
(1, 45000.00, 4500.00, 2000.00, 47500.00, 'Credit Card', '2026-11-25 10:18:00', 'Paid'),
(2, 45000.00, 4500.00, 0.00, 49500.00, 'Mobile Banking', '2026-11-25 10:25:00', 'Paid'),
(3, 6000.00, 600.00, 0.00, 6600.00, 'Debit Card', '2026-11-26 14:05:00', 'Refunded'),
(4, 85000.00, 8500.00, 5000.00, 88500.00, 'Credit Card', '2026-11-27 09:35:00', 'Paid'),
(5, 38000.00, 3800.00, 1800.00, 40000.00, 'Credit Card', '2026-11-28 18:50:00', 'Paid');





SELECT full_name, nationality, phone_number 
FROM PASSENGER;


SELECT 
    f.flight_number,
    dep.airport_name AS departure_airport,
    arr.airport_name AS arrival_airport
FROM FLIGHT f
JOIN AIRPORT dep ON f.departure_airport_id = dep.airport_id
JOIN AIRPORT arr ON f.arrival_airport_id = arr.airport_id;


SELECT full_name, email 
FROM PASSENGER 
WHERE full_name LIKE '%Rahman%';


SELECT 
    b.booking_id,
    p.full_name AS passenger_name,
    f.flight_number,
    b.booking_date
FROM BOOKING b
JOIN PASSENGER p ON b.passenger_id = p.passenger_id
JOIN FLIGHT f ON b.flight_id = f.flight_id;



SELECT 
    f.flight_number,
    a.model AS aircraft_model,
    a.seating_capacity
FROM FLIGHT f
JOIN AIRCRAFT a ON f.aircraft_id = a.aircraft_id
WHERE a.seating_capacity > (
    SELECT AVG(seating_capacity) FROM AIRCRAFT
);



SELECT 
    ap.airport_name,
    ap.airport_code,
    COUNT(f.flight_id) AS total_departing_flights
FROM AIRPORT ap
LEFT JOIN FLIGHT f ON ap.airport_id = f.departure_airport_id
GROUP BY ap.airport_id, ap.airport_name, ap.airport_code;



SELECT 
    ap.airport_name,
    ap.airport_code,
    ROUND(AVG(ac.seating_capacity), 2) AS avg_seating_capacity
FROM AIRPORT ap
JOIN FLIGHT f ON ap.airport_id = f.departure_airport_id
JOIN AIRCRAFT ac ON f.aircraft_id = ac.aircraft_id
GROUP BY ap.airport_id, ap.airport_name, ap.airport_code
HAVING AVG(ac.seating_capacity) > 200;



SELECT model, manufacturer, seating_capacity 
FROM AIRCRAFT;



SELECT 
    p.full_name AS passenger_name,
    COALESCE(SUM(pay.final_amount), 0.00) AS total_payment_amount
FROM PASSENGER p
LEFT JOIN BOOKING b ON p.passenger_id = b.passenger_id
LEFT JOIN PAYMENT pay ON b.booking_id = pay.booking_id
GROUP BY p.passenger_id, p.full_name;



DELIMITER //

CREATE TRIGGER trg_prevent_duplicate_seat
BEFORE INSERT ON BOOKING
FOR EACH ROW
BEGIN
    DECLARE seat_count INT;
    
    SELECT COUNT(*) INTO seat_count
    FROM BOOKING
    WHERE flight_id = NEW.flight_id 
      AND seat_number = NEW.seat_number
      AND booking_status <> 'Cancelled';
      
    IF seat_count > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: This seat is already booked for the selected flight!';
    END IF;
END //

DELIMITER ;




-- ১. Working Test (Flight 101-এ '15A' সিট খালি আছে, তাই ইনসার্ট সফল হবে):
INSERT INTO BOOKING (passenger_id, flight_id, seat_number, travel_class, booking_status)
VALUES (3, 101, '15A', 'Economy', 'Confirmed');

-- ২. Failing Test (Flight 101-এ '12A' আগে থেকেই বুক করা, তাই Trigger ব্লক করবে):
INSERT INTO BOOKING (passenger_id, flight_id, seat_number, travel_class, booking_status)
VALUES (4, 101, '12A', 'Business', 'Confirmed');
-- Expected Error: ERROR 1644 (45000): Error: This seat is already booked for the selected flight!



DELIMITER //

CREATE TRIGGER trg_update_final_amount
BEFORE UPDATE ON PAYMENT
FOR EACH ROW
BEGIN
    SET NEW.final_amount = NEW.amount + NEW.tax - NEW.discount;
END //

DELIMITER ;



-- Payment ID 2-এ আগে discount ছিল 0.00 এবং final_amount ছিল 49500.00
UPDATE PAYMENT 
SET discount = 1500.00 
WHERE payment_id = 2;

-- ভেরিফিকেশন কোয়েরি (final_amount স্বয়ংক্রিয়ভাবে 48000.00 হয়ে যাবে):
SELECT payment_id, amount, tax, discount, final_amount 
FROM PAYMENT 
WHERE payment_id = 2;




DELIMITER //

CREATE TRIGGER trg_log_deleted_booking
AFTER DELETE ON BOOKING
FOR EACH ROW
BEGIN
    INSERT INTO BOOKING_LOG (
        booking_id, passenger_id, flight_id, booking_date, 
        seat_number, travel_class, booking_status, deleted_at
    )
    VALUES (
        OLD.booking_id, OLD.passenger_id, OLD.flight_id, OLD.booking_date,
        OLD.seat_number, OLD.travel_class, OLD.booking_status, NOW()
    );
END //

DELIMITER ;



-- Booking ID 6 ডিলিট করা হলো (যার বিপরীতে কোনো পেমেন্ট রেকর্ড নেই)
DELETE FROM BOOKING WHERE booking_id = 6;

-- ভেরিফিকেশন কোয়েরি (BOOKING_LOG টেবিলে ডিলিট হওয়া তথ্য ও সময় দেখা যাবে):
SELECT * FROM BOOKING_LOG;


-- ১. তিনটি ভিন্ন রোল-ভিত্তিক ইউজার তৈরি করা
CREATE USER IF NOT EXISTS 'airline_admin'@'localhost' IDENTIFIED BY 'Admin@1234';
CREATE USER IF NOT EXISTS 'airline_staff'@'localhost' IDENTIFIED BY 'Staff@1234';
CREATE USER IF NOT EXISTS 'airline_readonly'@'localhost' IDENTIFIED BY 'Read@1234';

-- ২. Privileges প্রদান করা (GRANT)
-- Admin: সম্পূর্ণ ডাটাবেসের সব অধিকার
GRANT ALL PRIVILEGES ON airline_reservation.* TO 'airline_admin'@'localhost';

-- Staff: বুকিং, প্যাসেঞ্জার ও পেমেন্ট ম্যানেজ করার সীমিত অধিকার
GRANT SELECT, INSERT, UPDATE ON airline_reservation.BOOKING TO 'airline_staff'@'localhost';
GRANT SELECT, INSERT, UPDATE ON airline_reservation.PASSENGER TO 'airline_staff'@'localhost';
GRANT SELECT, INSERT, UPDATE ON airline_reservation.PAYMENT TO 'airline_staff'@'localhost';
GRANT SELECT ON airline_reservation.FLIGHT TO 'airline_staff'@'localhost';

-- Read-Only Auditor: শুধুমাত্র ডাটা দেখার অধিকার
GRANT SELECT ON airline_reservation.* TO 'airline_readonly'@'localhost';

-- ৩. অধিকার ফিরিয়ে নেওয়া (REVOKE)
-- স্টাফ ইউজারের কাছ থেকে PAYMENT টেবিল UPDATE করার অধিকার তুলে নেওয়া হলো
REVOKE UPDATE ON airline_reservation.PAYMENT FROM 'airline_staff'@'localhost';

-- ৪. পরিবর্তনগুলো কার্যকর করা
FLUSH PRIVILEGES;

-- ৫. ইউজারের বর্তমান পারমিশন চেক করা (SHOW GRANTS)
SHOW GRANTS FOR 'airline_admin'@'localhost';
SHOW GRANTS FOR 'airline_staff'@'localhost';
SHOW GRANTS FOR 'airline_readonly'@'localhost';



USE airline_reservation;

-- USERS টেবিল নিশ্চিত করা (Task 2 অনুযায়ী)
CREATE TABLE IF NOT EXISTS USERS (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- বিদ্যমান টেবিলগুলো যাচাই করা
SELECT * FROM FLIGHT;
SELECT * FROM USERS;