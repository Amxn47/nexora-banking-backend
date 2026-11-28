-- ============================================================
-- NEXORA FINANCIAL TECHNOLOGIES - TRAINING DATABASE
-- MySQL 8.0.46+
--
-- WARNING: This script DROPS and recreates nexora_banking.
-- It permanently deletes the existing nexora_banking database and all its tables.
-- Run only if you are happy to delete the existing training data.
--
-- Recommended MySQL Workbench setting:
-- Edit > Preferences > SQL Editor >
-- DBMS connection read timeout interval = 600 seconds
--
-- All records are fictional synthetic data.
-- ============================================================

SET SESSION FOREIGN_KEY_CHECKS = 0;
DROP DATABASE IF EXISTS nexora_banking;
CREATE DATABASE nexora_banking
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;
USE nexora_banking;
SET SESSION FOREIGN_KEY_CHECKS = 1;

-- ------------------------------------------------------------
-- 1. SCHEMA: 10 business tables
-- ------------------------------------------------------------

CREATE TABLE banks (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    bank_code VARCHAR(20) NOT NULL UNIQUE,
    bank_name VARCHAR(150) NOT NULL,
    country VARCHAR(60) NOT NULL DEFAULT 'India',
    headquarters_city VARCHAR(100),
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE branches (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    bank_id BIGINT UNSIGNED NOT NULL,
    branch_code VARCHAR(30) NOT NULL,
    branch_name VARCHAR(150) NOT NULL,
    ifsc_code VARCHAR(15) NOT NULL UNIQUE,
    city VARCHAR(100),
    state VARCHAR(100),
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uk_branch_bank_code (bank_id, branch_code),
    CONSTRAINT fk_branch_bank FOREIGN KEY (bank_id) REFERENCES banks(id)
) ENGINE=InnoDB;

CREATE TABLE employees (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    employee_code VARCHAR(30) NOT NULL UNIQUE,
    first_name VARCHAR(80) NOT NULL,
    last_name VARCHAR(80),
    email VARCHAR(150) NOT NULL UNIQUE,
    department VARCHAR(80),
    designation VARCHAR(100),
    employment_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    hired_at DATE
) ENGINE=InnoDB;

CREATE TABLE service_plans (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    plan_code VARCHAR(30) NOT NULL UNIQUE,
    plan_name VARCHAR(120) NOT NULL,
    category VARCHAR(80) NOT NULL,
    monthly_fee DECIMAL(14,2) NOT NULL,
    sla_hours INT NOT NULL,
    active BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;

CREATE TABLE bank_services (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    bank_id BIGINT UNSIGNED NOT NULL,
    service_plan_id BIGINT UNSIGNED NOT NULL,
    contract_reference VARCHAR(50) NOT NULL UNIQUE,
    start_date DATE NOT NULL,
    end_date DATE,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    CONSTRAINT fk_bs_bank FOREIGN KEY (bank_id) REFERENCES banks(id),
    CONSTRAINT fk_bs_plan FOREIGN KEY (service_plan_id) REFERENCES service_plans(id)
) ENGINE=InnoDB;

CREATE TABLE customers (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    bank_id BIGINT UNSIGNED NOT NULL,
    customer_number VARCHAR(40) NOT NULL,
    first_name VARCHAR(80) NOT NULL,
    last_name VARCHAR(80),
    email VARCHAR(150),
    phone VARCHAR(20),
    date_of_birth DATE,
    city VARCHAR(100),
    state VARCHAR(100),
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uk_customer_number (bank_id, customer_number),
    CONSTRAINT fk_customer_bank FOREIGN KEY (bank_id) REFERENCES banks(id)
) ENGINE=InnoDB;

CREATE TABLE accounts (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    bank_id BIGINT UNSIGNED NOT NULL,
    customer_id BIGINT UNSIGNED NOT NULL,
    branch_id BIGINT UNSIGNED NOT NULL,
    account_number VARCHAR(30) NOT NULL UNIQUE,
    account_type VARCHAR(30) NOT NULL,
    currency CHAR(3) NOT NULL DEFAULT 'INR',
    balance DECIMAL(19,4) NOT NULL DEFAULT 0,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    opened_at DATETIME NOT NULL,
    CONSTRAINT fk_account_bank FOREIGN KEY (bank_id) REFERENCES banks(id),
    CONSTRAINT fk_account_customer FOREIGN KEY (customer_id) REFERENCES customers(id),
    CONSTRAINT fk_account_branch FOREIGN KEY (branch_id) REFERENCES branches(id)
) ENGINE=InnoDB;

CREATE TABLE transactions (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    bank_id BIGINT UNSIGNED NOT NULL,
    account_id BIGINT UNSIGNED NOT NULL,
    transaction_reference VARCHAR(60) NOT NULL UNIQUE,
    transaction_type VARCHAR(30) NOT NULL,
    amount DECIMAL(19,4) NOT NULL,
    currency CHAR(3) NOT NULL DEFAULT 'INR',
    channel VARCHAR(30) NOT NULL,
    status VARCHAR(20) NOT NULL,
    created_at DATETIME NOT NULL,
    processed_at DATETIME,
    CONSTRAINT fk_transaction_bank FOREIGN KEY (bank_id) REFERENCES banks(id),
    CONSTRAINT fk_transaction_account FOREIGN KEY (account_id) REFERENCES accounts(id)
) ENGINE=InnoDB;

CREATE TABLE support_tickets (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    bank_id BIGINT UNSIGNED NOT NULL,
    customer_id BIGINT UNSIGNED,
    assigned_employee_id BIGINT UNSIGNED,
    ticket_number VARCHAR(40) NOT NULL UNIQUE,
    category VARCHAR(60) NOT NULL,
    priority VARCHAR(20) NOT NULL,
    status VARCHAR(30) NOT NULL,
    subject VARCHAR(200) NOT NULL,
    description TEXT,
    created_at DATETIME NOT NULL,
    resolved_at DATETIME,
    CONSTRAINT fk_ticket_bank FOREIGN KEY (bank_id) REFERENCES banks(id),
    CONSTRAINT fk_ticket_customer FOREIGN KEY (customer_id) REFERENCES customers(id),
    CONSTRAINT fk_ticket_employee FOREIGN KEY (assigned_employee_id) REFERENCES employees(id)
) ENGINE=InnoDB;

CREATE TABLE audit_logs (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    bank_id BIGINT UNSIGNED,
    employee_id BIGINT UNSIGNED,
    action VARCHAR(100) NOT NULL,
    entity_type VARCHAR(80) NOT NULL,
    entity_id BIGINT UNSIGNED NOT NULL,
    ip_address VARCHAR(45),
    details LONGTEXT,
    created_at DATETIME NOT NULL,
    CONSTRAINT fk_audit_bank FOREIGN KEY (bank_id) REFERENCES banks(id),
    CONSTRAINT fk_audit_employee FOREIGN KEY (employee_id) REFERENCES employees(id)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 2. TEMPORARY NUMBER SOURCE: 0 to 99,999
-- This is a temporary helper, not an eleventh business table.
-- Keep this Workbench connection open until the script finishes.
-- ------------------------------------------------------------

CREATE TEMPORARY TABLE seq_100k (
    n INT NOT NULL PRIMARY KEY
) ENGINE=InnoDB;

INSERT INTO seq_100k (n)
SELECT d0.d
     + d1.d * 10
     + d2.d * 100
     + d3.d * 1000
     + d4.d * 10000
FROM
 (SELECT 0 d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
  UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) d0
CROSS JOIN
 (SELECT 0 d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
  UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) d1
CROSS JOIN
 (SELECT 0 d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
  UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) d2
CROSS JOIN
 (SELECT 0 d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
  UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) d3
CROSS JOIN
 (SELECT 0 d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
  UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) d4;

-- ------------------------------------------------------------
-- 3. MASTER DATA
-- ------------------------------------------------------------

INSERT INTO banks (bank_code, bank_name, country, headquarters_city, status)
SELECT CONCAT('BNK', LPAD(n + 1, 5, '0')),
       CONCAT('Client Bank ', LPAD(n + 1, 4, '0')),
       'India',
       ELT(MOD(n, 10) + 1, 'Mumbai', 'Delhi', 'Chennai', 'Bengaluru',
           'Hyderabad', 'Pune', 'Kolkata', 'Jaipur', 'Ahmedabad', 'Kochi'),
       IF(MOD(n, 20) = 0, 'INACTIVE', 'ACTIVE')
FROM seq_100k WHERE n < 500;

INSERT INTO branches (bank_id, branch_code, branch_name, ifsc_code, city, state)
SELECT FLOOR(n / 20) + 1,
       CONCAT('BR', LPAD(MOD(n, 20) + 1, 4, '0')),
       CONCAT('Branch ', LPAD(n + 1, 5, '0')),
       CONCAT('NXOR0', LPAD(n + 1, 6, '0')),
       ELT(MOD(n, 10) + 1, 'Mumbai', 'Delhi', 'Chennai', 'Bengaluru',
           'Hyderabad', 'Pune', 'Kolkata', 'Jaipur', 'Ahmedabad', 'Kochi'),
       ELT(MOD(n, 10) + 1, 'Maharashtra', 'Delhi', 'Tamil Nadu', 'Karnataka',
           'Telangana', 'Maharashtra', 'West Bengal', 'Rajasthan', 'Gujarat', 'Kerala')
FROM seq_100k WHERE n < 10000;

INSERT INTO employees
(employee_code, first_name, last_name, email, department, designation, employment_status, hired_at)
SELECT CONCAT('EMP', LPAD(n + 1, 6, '0')),
       ELT(MOD(n, 10) + 1, 'Aarav', 'Vivaan', 'Aditya', 'Arjun', 'Ishita',
           'Diya', 'Ananya', 'Riya', 'Kabir', 'Meera'),
       CONCAT('Employee', n + 1),
       CONCAT('employee', n + 1, '@nexora.example'),
       ELT(MOD(n, 6) + 1, 'Engineering', 'Operations', 'Support', 'Risk', 'Compliance', 'Infrastructure'),
       ELT(MOD(n, 5) + 1, 'Software Engineer', 'Senior Analyst', 'Support Executive', 'Team Lead', 'Manager'),
       IF(MOD(n, 25) = 0, 'INACTIVE', 'ACTIVE'),
       DATE_ADD('2019-01-01', INTERVAL MOD(n * 17, 2500) DAY)
FROM seq_100k WHERE n < 1000;

INSERT INTO service_plans (plan_code, plan_name, category, monthly_fee, sla_hours, active)
SELECT CONCAT('PLAN', LPAD(n + 1, 5, '0')),
       CONCAT(ELT(MOD(n, 5) + 1, 'Payment Processing', 'Core Banking',
                  'KYC Verification', 'Fraud Monitoring', 'Loan Management'),
              ' - Plan ', LPAD(n + 1, 4, '0')),
       ELT(MOD(n, 5) + 1, 'PAYMENTS', 'CORE_BANKING', 'KYC', 'FRAUD', 'LENDING'),
       5000 + MOD(n * 7919, 495000),
       ELT(MOD(n, 4) + 1, 2, 4, 24, 48),
       IF(MOD(n, 20) = 0, FALSE, TRUE)
FROM seq_100k WHERE n < 500;

INSERT INTO bank_services
(bank_id, service_plan_id, contract_reference, start_date, end_date, status)
SELECT FLOOR(n / 20) + 1,
       MOD(n, 500) + 1,
       CONCAT('NEX-CON-', LPAD(n + 1, 8, '0')),
       DATE_ADD('2020-01-01', INTERVAL MOD(n * 13, 2000) DAY),
       NULL,
       IF(MOD(n, 15) = 0, 'INACTIVE', 'ACTIVE')
FROM seq_100k WHERE n < 10000;

-- ------------------------------------------------------------
-- 4. DATA GENERATION PROCEDURES
-- Large tables are inserted in 100,000-row batches.
-- INSERT IGNORE + unique business keys make reruns safer.
-- ------------------------------------------------------------

DELIMITER $$

CREATE PROCEDURE generate_customers()
BEGIN
    DECLARE v_start BIGINT DEFAULT 0;

    WHILE v_start < 1000000 DO
        INSERT IGNORE INTO customers
        (bank_id, customer_number, first_name, last_name, email, phone,
         date_of_birth, city, state, status)
        SELECT FLOOR((v_start + n) / 2000) + 1,
               CONCAT('CUST', LPAD(v_start + n + 1, 9, '0')),
               ELT(MOD(v_start + n, 10) + 1, 'Aarav', 'Vivaan', 'Aditya',
                   'Arjun', 'Ishaan', 'Diya', 'Ananya', 'Ishita', 'Meera', 'Riya'),
               CONCAT('Customer', v_start + n + 1),
               CONCAT('customer', v_start + n + 1, '@example.test'),
               CONCAT('9', LPAD(v_start + n, 9, '0')),
               DATE_ADD('1965-01-01', INTERVAL MOD((v_start + n) * 37, 17000) DAY),
               ELT(MOD(v_start + n, 10) + 1, 'Mumbai', 'Delhi', 'Chennai',
                   'Bengaluru', 'Hyderabad', 'Pune', 'Kolkata', 'Jaipur',
                   'Ahmedabad', 'Kochi'),
               ELT(MOD(v_start + n, 10) + 1, 'Maharashtra', 'Delhi', 'Tamil Nadu',
                   'Karnataka', 'Telangana', 'Maharashtra', 'West Bengal',
                   'Rajasthan', 'Gujarat', 'Kerala'),
               CASE
                 WHEN MOD(v_start + n, 25) = 0 THEN 'INACTIVE'
                 WHEN MOD(v_start + n, 40) = 0 THEN 'BLOCKED'
                 ELSE 'ACTIVE'
               END
        FROM seq_100k
        WHERE n < 100000;

        SET v_start = v_start + 100000;
    END WHILE;
END$$

CREATE PROCEDURE generate_accounts()
BEGIN
    DECLARE v_start BIGINT DEFAULT 0;

    WHILE v_start < 1000000 DO
        INSERT IGNORE INTO accounts
        (bank_id, customer_id, branch_id, account_number, account_type,
         currency, balance, status, opened_at)
        SELECT FLOOR((v_start + s.n) / 2000) + 1,
               (v_start + s.n) + 1,
               FLOOR((v_start + s.n) / 2000) * 20
                   + MOD(v_start + s.n, 20) + 1,
               CONCAT('NX', LPAD(((v_start + s.n) * 2) + slot.slot + 1, 14, '0')),
               CASE WHEN slot.slot = 0 THEN 'SAVINGS'
                    ELSE ELT(MOD(v_start + s.n, 3) + 1, 'CURRENT', 'SALARY', 'FIXED_DEPOSIT')
               END,
               'INR',
               ROUND(1000 + MOD((v_start + s.n + slot.slot) * 7919, 9999000) / 100, 2),
               CASE
                 WHEN MOD(v_start + s.n + slot.slot, 30) = 0 THEN 'FROZEN'
                 WHEN MOD(v_start + s.n + slot.slot, 25) = 0 THEN 'CLOSED'
                 ELSE 'ACTIVE'
               END,
               DATE_ADD('2018-01-01',
                   INTERVAL MOD((v_start + s.n + slot.slot) * 17, 3000) DAY)
        FROM seq_100k s
        CROSS JOIN (SELECT 0 AS slot UNION ALL SELECT 1 AS slot) slot
        WHERE s.n < 100000;

        SET v_start = v_start + 100000;
    END WHILE;
END$$

CREATE PROCEDURE generate_transaction_million(IN p_start BIGINT)
BEGIN
    DECLARE v_start BIGINT DEFAULT p_start;
    DECLARE v_end BIGINT DEFAULT p_start + 1000000;

    WHILE v_start < v_end DO
        INSERT IGNORE INTO transactions
        (bank_id, account_id, transaction_reference, transaction_type,
         amount, currency, channel, status, created_at, processed_at)
        SELECT FLOOR(MOD(v_start + n, 2000000) / 4000) + 1,
               MOD(v_start + n, 2000000) + 1,
               CONCAT('TXN', LPAD(v_start + n + 1, 12, '0')),
               ELT(MOD(v_start + n, 4) + 1, 'DEBIT', 'CREDIT', 'TRANSFER', 'PAYMENT'),
               ROUND(10 + MOD((v_start + n) * 7919, 999990) / 100, 2),
               'INR',
               ELT(MOD(v_start + n, 6) + 1, 'UPI', 'NEFT', 'RTGS', 'IMPS', 'ATM', 'BRANCH'),
               CASE
                 WHEN MOD(v_start + n, 100) < 94 THEN 'SUCCESS'
                 WHEN MOD(v_start + n, 100) < 98 THEN 'FAILED'
                 ELSE 'PENDING'
               END,
               DATE_ADD('2023-01-01', INTERVAL MOD((v_start + n) * 37, 1400) DAY),
               CASE WHEN MOD(v_start + n, 100) >= 98 THEN NULL
                    ELSE DATE_ADD(
                        DATE_ADD('2023-01-01', INTERVAL MOD((v_start + n) * 37, 1400) DAY),
                        INTERVAL MOD(v_start + n, 30) MINUTE)
               END
        FROM seq_100k
        WHERE n < 100000;

        SET v_start = v_start + 100000;
    END WHILE;
END$$

CREATE PROCEDURE generate_support_tickets()
BEGIN
    INSERT IGNORE INTO support_tickets
    (bank_id, customer_id, assigned_employee_id, ticket_number,
     category, priority, status, subject, description, created_at, resolved_at)
    SELECT FLOOR(MOD(n * 10, 1000000) / 2000) + 1,
           MOD(n * 10, 1000000) + 1,
           MOD(n, 1000) + 1,
           CONCAT('TKT', LPAD(n + 1, 9, '0')),
           ELT(MOD(n, 6) + 1, 'PAYMENT', 'ACCOUNT', 'CARD', 'KYC', 'NET_BANKING', 'FRAUD'),
           ELT(MOD(n, 4) + 1, 'LOW', 'MEDIUM', 'HIGH', 'CRITICAL'),
           ELT(MOD(n, 4) + 1, 'OPEN', 'IN_PROGRESS', 'RESOLVED', 'CLOSED'),
           CONCAT('Customer support request ', n + 1),
           CONCAT('Synthetic support case details for ticket ', n + 1),
           DATE_ADD('2024-01-01', INTERVAL MOD(n * 19, 900) DAY),
           CASE WHEN MOD(n, 4) < 2 THEN NULL
                ELSE DATE_ADD('2024-01-01', INTERVAL (MOD(n * 19, 900) + 1) DAY)
           END
    FROM seq_100k
    WHERE n < 100000;
END$$

CREATE PROCEDURE generate_audit_logs()
BEGIN
    DECLARE v_start BIGINT DEFAULT 0;

    WHILE v_start < 1000000 DO
        INSERT IGNORE INTO audit_logs
        (bank_id, employee_id, action, entity_type, entity_id,
         ip_address, details, created_at)
        SELECT MOD(v_start + n, 500) + 1,
               MOD(v_start + n, 1000) + 1,
               ELT(MOD(v_start + n, 6) + 1, 'CREATE', 'UPDATE', 'VIEW',
                   'LOGIN', 'LOGOUT', 'STATUS_CHANGE'),
               ELT(MOD(v_start + n, 5) + 1, 'CUSTOMER', 'ACCOUNT',
                   'TRANSACTION', 'SUPPORT_TICKET', 'BANK_SERVICE'),
               v_start + n + 1,
               CONCAT('10.', MOD(n, 255), '.', MOD(v_start + n, 255), '.',
                      MOD((v_start + n) DIV 255, 255)),
               JSON_OBJECT('source', 'synthetic-training-data',
                           'event_number', v_start + n + 1),
               DATE_ADD('2024-01-01', INTERVAL MOD((v_start + n) * 11, 900) DAY)
        FROM seq_100k
        WHERE n < 100000;

        SET v_start = v_start + 100000;
    END WHILE;
END$$

DELIMITER ;

-- ------------------------------------------------------------
-- 5. POPULATE LARGE DATASETS
-- Each transaction call creates 1 million rows (10 x 100k).
-- This keeps each Workbench execution bounded.
-- ------------------------------------------------------------

CALL generate_customers();
CALL generate_accounts();

CALL generate_transaction_million(0);
CALL generate_transaction_million(1000000);
CALL generate_transaction_million(2000000);
CALL generate_transaction_million(3000000);
CALL generate_transaction_million(4000000);
CALL generate_transaction_million(5000000);
CALL generate_transaction_million(6000000);
CALL generate_transaction_million(7000000);
CALL generate_transaction_million(8000000);
CALL generate_transaction_million(9000000);

CALL generate_support_tickets();
CALL generate_audit_logs();

-- ------------------------------------------------------------
-- 6. FINAL VALIDATION
-- Expected counts:
-- banks 500
-- branches 10,000
-- employees 1,000
-- service_plans 500
-- bank_services 10,000
-- customers 1,000,000
-- accounts 2,000,000
-- transactions 10,000,000
-- support_tickets 100,000
-- audit_logs 1,000,000
-- ------------------------------------------------------------

SELECT 'banks' AS table_name, COUNT(*) AS total_rows FROM banks
UNION ALL SELECT 'branches', COUNT(*) FROM branches
UNION ALL SELECT 'employees', COUNT(*) FROM employees
UNION ALL SELECT 'service_plans', COUNT(*) FROM service_plans
UNION ALL SELECT 'bank_services', COUNT(*) FROM bank_services
UNION ALL SELECT 'customers', COUNT(*) FROM customers
UNION ALL SELECT 'accounts', COUNT(*) FROM accounts
UNION ALL SELECT 'transactions', COUNT(*) FROM transactions
UNION ALL SELECT 'support_tickets', COUNT(*) FROM support_tickets
UNION ALL SELECT 'audit_logs', COUNT(*) FROM audit_logs;

-- Helpful relationship sanity checks
SELECT
    (SELECT COUNT(*) FROM customers) AS customers,
    (SELECT COUNT(*) FROM accounts) AS accounts,
    (SELECT COUNT(DISTINCT customer_id) FROM accounts) AS customers_with_accounts,
    (SELECT COUNT(*) FROM transactions) AS transactions,
    (SELECT COUNT(DISTINCT bank_id) FROM transactions) AS banks_with_transactions;
