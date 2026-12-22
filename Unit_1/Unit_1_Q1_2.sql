-- ============================================================
-- Name            : Anuj Singh
-- Roll Number     : RU-25-10332
-- Unit Number     : 1
-- Question Number : 1.2
-- Practical Title : Relational Database Design for a Clinic
-- Database        : PostgreSQL (run with psql)
-- ============================================================
DROP SCHEMA IF EXISTS q12 CASCADE;
CREATE SCHEMA q12;
SET search_path TO q12;
-- Data dictionary and theory: see Unit_1_Q1_2_notes.md
CREATE TABLE patient (
    patient_id SERIAL PRIMARY KEY,
    name       VARCHAR(60) NOT NULL,
    dob        DATE NOT NULL,
    phone      VARCHAR(15) NOT NULL UNIQUE
);
CREATE TABLE doctor (
    doctor_id      SERIAL PRIMARY KEY,
    name           VARCHAR(60) NOT NULL,
    specialization VARCHAR(40) NOT NULL,
    fee            NUMERIC(8,2) NOT NULL CHECK (fee >= 0)
);
CREATE TABLE appointment (
    appt_id    SERIAL PRIMARY KEY,
    patient_id INT NOT NULL REFERENCES patient,
    doctor_id  INT NOT NULL REFERENCES doctor,
    appt_time  TIMESTAMP NOT NULL,
    status     VARCHAR(10) NOT NULL DEFAULT 'Booked' CHECK (status IN ('Booked','Completed','Cancelled')),
    UNIQUE (doctor_id, appt_time)
);
CREATE TABLE prescription (
    prescription_id SERIAL PRIMARY KEY,
    appt_id  INT NOT NULL REFERENCES appointment,
    medicine VARCHAR(60) NOT NULL,
    dosage   VARCHAR(40) NOT NULL,
    days     INT NOT NULL CHECK (days > 0)
);
CREATE TABLE bill (
    bill_id  SERIAL PRIMARY KEY,
    appt_id  INT NOT NULL UNIQUE REFERENCES appointment,
    amount   NUMERIC(10,2) NOT NULL CHECK (amount >= 0),
    paid     BOOLEAN NOT NULL DEFAULT FALSE
);

-- Sample records = database INSTANCE at this moment
INSERT INTO patient (name,dob,phone) VALUES ('Riya Verma','2001-04-12','9000000001'),('Mohan Das','1975-09-30','9000000002');
INSERT INTO doctor (name,specialization,fee) VALUES ('Dr. Mehta','General',400),('Dr. Iyer','Dermatology',600);
INSERT INTO appointment (patient_id,doctor_id,appt_time,status) VALUES (1,1,'2026-12-01 10:00','Completed'),(2,2,'2026-12-01 11:00','Booked');
INSERT INTO prescription (appt_id,medicine,dosage,days) VALUES (1,'Paracetamol 500 mg','As directed by doctor',3);
INSERT INTO bill (appt_id,amount,paid) VALUES (1,400,TRUE);

-- SCHEMA (structure)
SELECT table_name, column_name, data_type FROM information_schema.columns
WHERE table_schema = 'q12' ORDER BY table_name, ordinal_position;

-- INSTANCE (data)
SELECT a.appt_id, p.name AS patient, d.name AS doctor, a.appt_time, a.status
FROM appointment a JOIN patient p USING (patient_id) JOIN doctor d USING (doctor_id) ORDER BY a.appt_id;

-- Consistency: double booking is rejected (ERROR expected)
INSERT INTO appointment (patient_id,doctor_id,appt_time) VALUES (2,1,'2026-12-01 10:00');

-- Recovery: an incomplete operation is rolled back
BEGIN;
UPDATE bill SET amount = 0 WHERE bill_id = 1;
ROLLBACK;
SELECT * FROM bill;
