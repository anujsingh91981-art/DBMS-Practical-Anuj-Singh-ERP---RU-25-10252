-- ============================================================
-- Name            : Anuj Singh
-- Roll Number     : RU-25-10332
-- Unit Number     : 3
-- Question Number : 3.1
-- Practical Title : Academic Records: DDL, DML and Constraints
-- Database        : PostgreSQL (run with psql)
-- ============================================================
DROP SCHEMA IF EXISTS q31 CASCADE;
CREATE SCHEMA q31;
SET search_path TO q31;
CREATE TABLE department (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(50) NOT NULL UNIQUE
);
CREATE TABLE student (
    student_id INT PRIMARY KEY,
    name VARCHAR(60) NOT NULL,
    email VARCHAR(80) NOT NULL UNIQUE,
    age INT CHECK (age BETWEEN 16 AND 40),
    dept_id INT NOT NULL REFERENCES department
);
CREATE TABLE faculty (
    faculty_id INT PRIMARY KEY,
    name VARCHAR(60) NOT NULL,
    salary NUMERIC(10,2) CHECK (salary > 0),
    dept_id INT NOT NULL REFERENCES department
);
CREATE TABLE course (
    course_id VARCHAR(8) PRIMARY KEY,
    title VARCHAR(60) NOT NULL UNIQUE,
    credits INT NOT NULL CHECK (credits BETWEEN 1 AND 6),
    faculty_id INT REFERENCES faculty,
    dept_id INT NOT NULL REFERENCES department
);
CREATE TABLE enrollment (
    student_id INT REFERENCES student ON DELETE CASCADE,
    course_id VARCHAR(8) REFERENCES course,
    grade VARCHAR(2) CHECK (grade IN ('O','A+','A','B+','B','C','F')),
    PRIMARY KEY (student_id, course_id)
);

INSERT INTO department VALUES (1,'Computer Science'),(2,'Electronics'),(3,'Mathematics');
INSERT INTO student VALUES
(1,'Aarav','aarav@u.edu',19,1),(2,'Diya','diya@u.edu',20,1),(3,'Kabir','kabir@u.edu',19,2),(4,'Meera','meera@u.edu',21,3),
(5,'Rohan','rohan@u.edu',20,2),(6,'Isha','isha@u.edu',19,1),(7,'Yash','yash@u.edu',22,3),(8,'Zoya','zoya@u.edu',20,1);
INSERT INTO faculty VALUES (1,'Prof. Nair',80000,1),(2,'Prof. Sen',75000,2),(3,'Prof. Das',70000,3),(4,'Prof. Paul',72000,1);
INSERT INTO course VALUES ('CS101','Programming',4,1,1),('CS201','DBMS',4,4,1),('EC101','Basic Electronics',3,2,2),
('EC201','Signals',3,2,2),('MA101','Calculus',4,3,3),('MA201','Statistics',3,3,3);
INSERT INTO enrollment VALUES (1,'CS101','A'),(1,'CS201','A+'),(2,'CS201','O'),(2,'MA101','B+'),(3,'EC101','B'),(3,'EC201','A'),
(4,'MA101','A'),(5,'EC101','C'),(6,'CS101','B+'),(6,'CS201','A'),(7,'MA201','B'),(8,'CS101','O');

-- ALTER
ALTER TABLE student ADD COLUMN phone VARCHAR(15);
ALTER TABLE faculty ALTER COLUMN name TYPE VARCHAR(100);
ALTER TABLE course ADD CONSTRAINT chk_course_id CHECK (course_id ~ '^[A-Z]{2}[0-9]{3}$');

-- UPDATE
UPDATE student SET phone = '9000000010' WHERE student_id = 1;
UPDATE faculty SET salary = salary * 1.10 WHERE dept_id = 1;
UPDATE enrollment SET grade = 'A' WHERE student_id = 5 AND course_id = 'EC101';

-- Safe DELETE inside a transaction, checked before commit
BEGIN;
SELECT * FROM enrollment WHERE student_id = 7;
DELETE FROM student WHERE student_id = 7;
SELECT COUNT(*) AS remaining_students FROM student;
COMMIT;

-- DROP
CREATE TABLE temp_notice (id INT, msg TEXT);
DROP TABLE temp_notice;

SELECT * FROM student ORDER BY student_id;
SELECT * FROM faculty ORDER BY faculty_id;
SELECT * FROM enrollment ORDER BY student_id, course_id;

-- Constraint demonstrations: each must raise an ERROR
INSERT INTO student VALUES (9,'Test','aarav@u.edu',20,1,NULL);  -- UNIQUE
INSERT INTO student VALUES (9,NULL,'t@u.edu',20,1,NULL);        -- NOT NULL
INSERT INTO student VALUES (9,'Test','t@u.edu',12,1,NULL);      -- CHECK
INSERT INTO student VALUES (9,'Test','t@u.edu',20,9,NULL);      -- FOREIGN KEY
DELETE FROM department WHERE dept_id = 1;                       -- referenced row
