-- ============================================================
-- Name            : Anuj Singh
-- Roll Number     : RU-25-10332
-- Unit Number     : 2
-- Question Number : 2.1
-- Practical Title : ER Model for a Campus Placement System
-- Database        : PostgreSQL (run with psql)
-- ============================================================
DROP SCHEMA IF EXISTS q21 CASCADE;
CREATE SCHEMA q21;
SET search_path TO q21;
-- ER diagram, cardinality and participation: see Unit_2_Q2_1_notes.md
CREATE TABLE department (
    dept_id   INT PRIMARY KEY,
    dept_name VARCHAR(50) NOT NULL UNIQUE
);
CREATE TABLE student (
    student_id INT PRIMARY KEY,
    first_name VARCHAR(30) NOT NULL,          -- composite attribute: name
    last_name  VARCHAR(30) NOT NULL,
    dob        DATE NOT NULL,                 -- age is derived from this
    cgpa       NUMERIC(4,2) CHECK (cgpa BETWEEN 0 AND 10),
    dept_id    INT NOT NULL REFERENCES department
);
CREATE TABLE student_skill (                  -- multivalued attribute
    student_id INT REFERENCES student ON DELETE CASCADE,
    skill      VARCHAR(30),
    PRIMARY KEY (student_id, skill)
);
CREATE TABLE company (
    company_id INT PRIMARY KEY,
    name       VARCHAR(60) NOT NULL UNIQUE,
    city       VARCHAR(40)
);
CREATE TABLE job (
    job_id     INT PRIMARY KEY,
    company_id INT NOT NULL REFERENCES company,
    title      VARCHAR(50) NOT NULL,
    package_lpa NUMERIC(5,2) CHECK (package_lpa > 0),
    min_cgpa   NUMERIC(4,2) NOT NULL
);
CREATE TABLE application (                    -- resolves Student M:N Job
    application_id INT PRIMARY KEY,
    student_id INT NOT NULL REFERENCES student,
    job_id     INT NOT NULL REFERENCES job,
    applied_on DATE NOT NULL DEFAULT CURRENT_DATE,
    status     VARCHAR(12) NOT NULL DEFAULT 'Applied' CHECK (status IN ('Applied','Shortlisted','Selected','Rejected')),
    UNIQUE (student_id, job_id)
);
CREATE TABLE interview (
    application_id INT REFERENCES application ON DELETE CASCADE,
    round_no  INT CHECK (round_no > 0),
    held_on   DATE NOT NULL,
    result    VARCHAR(8) CHECK (result IN ('Pass','Fail','Pending')),
    PRIMARY KEY (application_id, round_no)    -- weak entity
);
INSERT INTO department VALUES (1,'CSE'),(2,'ECE');
INSERT INTO student VALUES (1,'Aman','Gupta','2005-02-10',8.40,1),(2,'Sneha','Rao','2004-11-22',9.10,1),(3,'Vikas','Jain','2005-07-05',7.20,2);
INSERT INTO student_skill VALUES (1,'SQL'),(1,'Java'),(2,'Python'),(3,'VLSI');
INSERT INTO company VALUES (1,'TechNova','Pune'),(2,'CircuitWorks','Indore');
INSERT INTO job VALUES (1,1,'Backend Developer',8.5,7.5),(2,2,'Design Engineer',6.0,7.0);
INSERT INTO application VALUES (1,1,1,'2026-11-01','Shortlisted'),(2,2,1,'2026-11-02','Selected'),(3,3,2,'2026-11-03','Applied');
INSERT INTO interview VALUES (1,1,'2026-11-10','Pass'),(2,1,'2026-11-10','Pass'),(2,2,'2026-11-12','Pass');

SELECT student_id, first_name || ' ' || last_name AS name,
       EXTRACT(YEAR FROM age(dob))::INT AS derived_age FROM student ORDER BY student_id;
SELECT s.first_name, c.name AS company, j.title, a.status, COUNT(i.round_no) AS rounds
FROM application a JOIN student s USING (student_id) JOIN job j USING (job_id)
JOIN company c USING (company_id) LEFT JOIN interview i USING (application_id)
GROUP BY a.application_id, s.first_name, c.name, j.title, a.status ORDER BY a.application_id;
