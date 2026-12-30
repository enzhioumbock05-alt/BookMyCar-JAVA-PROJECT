-- Car Rental and Fleet Management System 
-- Business rules applied by the Java application:
--   deposit = 30% of the rental price (including driver)
--   PENDING (deposit unpaid) bookings do not hold the car
--   balance due before handover; after 6 hours unpaid = NO_SHOW
--   NO_SHOW: no refund. Cancel: 90% refund if 24h+ before start, else 75%
--   late: 6h free, then each started 6h block = 30% of guarantee
-- Money is in FCFA. WARNING: the next line deletes any existing car_rental database.
DROP DATABASE IF EXISTS car_rental;
CREATE DATABASE car_rental CHARACTER SET utf8mb4;
USE car_rental;

-- Login accounts for staff, customers and drivers
CREATE TABLE user_account (
  id            INT AUTO_INCREMENT PRIMARY KEY,
  username      VARCHAR(50)  NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  role          ENUM('ADMIN','AGENT','CUSTOMER','DRIVER') NOT NULL,
  is_active     BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE customer (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  user_id    INT UNIQUE,                 -- empty if no online account
  full_name  VARCHAR(100) NOT NULL,
  phone      VARCHAR(20)  NOT NULL UNIQUE,
  id_card_no VARCHAR(30)  NOT NULL UNIQUE,
  licence_no VARCHAR(30)  UNIQUE,        -- optional
  FOREIGN KEY (user_id) REFERENCES user_account(id)
);

CREATE TABLE category (
  id   INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(30) NOT NULL UNIQUE
);

CREATE TABLE vehicle (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  category_id INT NOT NULL,
  plate_no    VARCHAR(15) NOT NULL UNIQUE,
  model       VARCHAR(60) NOT NULL,
  daily_rate  DECIMAL(10,2) NOT NULL,
  gps_device_no VARCHAR(30) NOT NULL UNIQUE,
  status      ENUM('AVAILABLE','RENTED','MAINTENANCE') NOT NULL DEFAULT 'AVAILABLE',
  FOREIGN KEY (category_id) REFERENCES category(id),
  CHECK (daily_rate > 0)
);

CREATE TABLE driver (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  user_id    INT UNIQUE,                 -- driver's portal login
  full_name  VARCHAR(100) NOT NULL,
  phone      VARCHAR(20)  NOT NULL UNIQUE,
  licence_no VARCHAR(30)  NOT NULL UNIQUE,
  daily_fee  DECIMAL(10,2) NOT NULL,
  CHECK (daily_fee > 0),
  FOREIGN KEY (user_id) REFERENCES user_account(id)
);

CREATE TABLE booking (
  id                    INT AUTO_INCREMENT PRIMARY KEY,
  customer_id           INT NOT NULL,
  vehicle_id            INT NOT NULL,
  driver_id             INT,             -- empty = no driver
  created_at            DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  start_at              DATETIME NOT NULL,
  end_at                DATETIME NOT NULL,
  daily_rate_at_booking DECIMAL(10,2) NOT NULL,
  driver_fee_at_booking DECIMAL(10,2) NOT NULL DEFAULT 0,
  deposit_amount        DECIMAL(10,2) NOT NULL,
  status                ENUM('PENDING','CONFIRMED','ACTIVE','COMPLETED','CANCELLED','NO_SHOW')
                        NOT NULL DEFAULT 'PENDING',
  cancelled_at          DATETIME,
  FOREIGN KEY (customer_id) REFERENCES customer(id),
  FOREIGN KEY (vehicle_id)  REFERENCES vehicle(id),
  FOREIGN KEY (driver_id)   REFERENCES driver(id),
  CHECK (end_at > start_at),
  CHECK (daily_rate_at_booking > 0),
  CHECK (deposit_amount > 0),
  CHECK ((driver_id IS NULL AND driver_fee_at_booking = 0)
      OR (driver_id IS NOT NULL AND driver_fee_at_booking > 0)),
  CHECK ((status = 'CANCELLED' AND cancelled_at IS NOT NULL)
      OR (status <> 'CANCELLED' AND cancelled_at IS NULL)),
  INDEX idx_booking_vehicle_dates (vehicle_id, start_at, end_at),
  INDEX idx_booking_status (status)
);

-- A booking needs either a customer licence or one of our drivers
DELIMITER $$
CREATE TRIGGER booking_licence_insert BEFORE INSERT ON booking FOR EACH ROW
BEGIN
  IF NEW.driver_id IS NULL AND
     (SELECT licence_no FROM customer WHERE id = NEW.customer_id) IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Licence required without a driver';
  END IF;
END$$
CREATE TRIGGER booking_licence_update BEFORE UPDATE ON booking FOR EACH ROW
BEGIN
  IF NEW.driver_id IS NULL AND
     (SELECT licence_no FROM customer WHERE id = NEW.customer_id) IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Licence required without a driver';
  END IF;
END$$
DELIMITER ;

CREATE TABLE rental_contract (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  booking_id  INT NOT NULL UNIQUE,
  agent_id    INT NOT NULL,              -- staff member who handed over the car
  checkout_at DATETIME NOT NULL,
  returned_at DATETIME,
  start_km    INT NOT NULL,
  end_km      INT,
  id_copy_received    BOOLEAN NOT NULL,   -- signed ID copy stating its purpose
  guarantee_amount    DECIMAL(10,2) NOT NULL DEFAULT 100000,
  guarantee_returned  DECIMAL(10,2),      -- empty until settled
  CHECK (id_copy_received = TRUE),
  CHECK (guarantee_amount > 0),
  CHECK (guarantee_returned >= 0 AND guarantee_returned <= guarantee_amount),
  FOREIGN KEY (booking_id) REFERENCES booking(id),
  FOREIGN KEY (agent_id)   REFERENCES user_account(id),
  CHECK (returned_at >= checkout_at),
  CHECK (start_km >= 0),
  CHECK (end_km >= start_km)
);

CREATE TABLE invoice (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  booking_id INT NOT NULL UNIQUE,
  issued_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (booking_id) REFERENCES booking(id)
);

CREATE TABLE invoice_line (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  invoice_id INT NOT NULL,
  line_type  ENUM('RENTAL','DRIVER','LATE_FEE','DAMAGE') NOT NULL,
  amount     DECIMAL(10,2) NOT NULL,
  FOREIGN KEY (invoice_id) REFERENCES invoice(id),
  UNIQUE (invoice_id, line_type),
  CHECK (amount > 0)
);

CREATE TABLE payment (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  invoice_id INT NOT NULL,
  kind       ENUM('PAYMENT','REFUND') NOT NULL DEFAULT 'PAYMENT',
  amount     DECIMAL(10,2) NOT NULL,
  method     ENUM('CASH','MTN_MOMO','ORANGE_MONEY','CARD','GUARANTEE') NOT NULL,
  paid_at    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (invoice_id) REFERENCES invoice(id),
  CHECK (amount > 0),
  INDEX idx_payment_date (paid_at)
);

CREATE TABLE maintenance (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  vehicle_id  INT NOT NULL,
  description VARCHAR(255) NOT NULL,
  start_date  DATE NOT NULL,
  end_date    DATE,
  cost        DECIMAL(10,2) NOT NULL DEFAULT 0,
  FOREIGN KEY (vehicle_id) REFERENCES vehicle(id),
  CHECK (end_date >= start_date),
  CHECK (cost >= 0)
);

CREATE TABLE damage_report (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  contract_id INT NOT NULL,
  description VARCHAR(255) NOT NULL,
  repair_cost DECIMAL(10,2) NOT NULL DEFAULT 0,
  reported_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (contract_id) REFERENCES rental_contract(id),
  CHECK (repair_cost >= 0)
);

-- SAMPLE DATA (password hashes are placeholders, not real logins)
INSERT INTO user_account (id, username, password_hash, role) VALUES
(1,'admin','REPLACE_WITH_HASH','ADMIN'),
(2,'agent1','REPLACE_WITH_HASH','AGENT'),
(3,'amina','REPLACE_WITH_HASH','CUSTOMER'),
(4,'jean','REPLACE_WITH_HASH','DRIVER');

INSERT INTO customer (id, user_id, full_name, phone, id_card_no, licence_no) VALUES
(1,3,'Amina Bello','+237600000001','ID-0001','LIC-0001'),
(2,NULL,'Paul Ndzi','+237600000002','ID-0002','LIC-0002'),
(3,NULL,'Claire Mbarga','+237600000003','ID-0003',NULL);

INSERT INTO category (id, name) VALUES (1,'Sedan'), (2,'SUV'), (3,'Pickup');

INSERT INTO vehicle (id, category_id, plate_no, model, daily_rate, gps_device_no, status) VALUES
(1,1,'CE-001-AA','Toyota Corolla',40000,'GPS-0001','AVAILABLE'),
(2,2,'CE-002-BB','Toyota RAV4',60000,'GPS-0002','RENTED'),
(3,3,'LT-003-CC','Toyota Hilux',75000,'GPS-0003','MAINTENANCE');

INSERT INTO driver (id, user_id, full_name, phone, licence_no, daily_fee) VALUES
(1,4,'Jean Fotso','+237600000010','DRV-0001',10000);

INSERT INTO booking (id, customer_id, vehicle_id, driver_id, created_at, start_at, end_at,
  daily_rate_at_booking, driver_fee_at_booking, deposit_amount, status, cancelled_at) VALUES
(1,1,1,NULL,'2026-12-08 10:00','2026-12-10 09:00','2026-12-12 09:00',40000,0,24000,'COMPLETED',NULL),
(2,3,2,1,'2026-12-27 08:00','2026-12-27 09:00','2026-12-30 09:00',60000,10000,63000,'ACTIVE',NULL),
(3,2,1,NULL,'2026-12-20 11:00','2027-01-05 09:00','2027-01-07 09:00',40000,0,24000,'CANCELLED','2026-12-22 15:00');

INSERT INTO rental_contract (id, booking_id, agent_id, checkout_at, returned_at, start_km, end_km,
  id_copy_received, guarantee_amount, guarantee_returned) VALUES
(1,1,2,'2026-12-10 09:00','2026-12-12 17:00',52000,52400,TRUE,100000,55000),
(2,2,2,'2026-12-27 09:00',NULL,31000,NULL,TRUE,100000,NULL);

INSERT INTO invoice (id, booking_id, issued_at) VALUES
(1,1,'2026-12-08 10:00'), (2,2,'2026-12-27 08:00'), (3,3,'2026-12-20 11:00');

INSERT INTO invoice_line (invoice_id, line_type, amount) VALUES
(1,'RENTAL',80000), (1,'LATE_FEE',30000), (1,'DAMAGE',15000),
(2,'RENTAL',180000), (2,'DRIVER',30000),
(3,'RENTAL',80000);

INSERT INTO payment (invoice_id, kind, amount, method, paid_at) VALUES
(1,'PAYMENT',24000,'MTN_MOMO','2026-12-08 10:05'),
(1,'PAYMENT',56000,'CASH','2026-12-10 08:50'),
(1,'PAYMENT',45000,'GUARANTEE','2026-12-12 17:15'),
(2,'PAYMENT',210000,'ORANGE_MONEY','2026-12-27 08:05'),
(3,'PAYMENT',24000,'MTN_MOMO','2026-12-20 11:05'),
(3,'REFUND',21600,'MTN_MOMO','2026-12-22 15:10');

INSERT INTO maintenance (vehicle_id, description, start_date, end_date, cost) VALUES
(3,'Brake replacement','2026-12-26',NULL,45000);

INSERT INTO damage_report (contract_id, description, repair_cost, reported_at) VALUES
(1,'Scratch on rear bumper',15000,'2026-12-12 17:05');
