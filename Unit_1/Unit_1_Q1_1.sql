-- ============================================================
-- Name            : Anuj Singh
-- Roll Number     : RU-25-10332
-- Unit Number     : 1
-- Question Number : 1.1
-- Practical Title : University Database Blueprint
-- Database        : PostgreSQL (run with psql)
-- ============================================================
DROP SCHEMA IF EXISTS q11 CASCADE;
CREATE SCHEMA q11;
SET search_path TO q11;
-- Theory (users, three-schema diagram, data independence): see Unit_1_Q1_1_notes.md

-- CONCEPTUAL LEVEL: logical schema
CREATE TABLE department (
    dept_id   INT PRIMARY KEY,
    dept_name VARCHAR(60) NOT NULL UNIQUE
);
CREATE TABLE student (
    student_id INT PRIMARY KEY,
    name       VARCHAR(60) NOT NULL,
    email      VARCHAR(80) NOT NULL UNIQUE,
    dept_id    INT NOT NULL REFERENCES department
);
CREATE TABLE course (
    course_id VARCHAR(8) PRIMARY KEY,
    title     VARCHAR(80) NOT NULL,
    credits   INT NOT NULL CHECK (credits BETWEEN 1 AND 6),
    dept_id   INT NOT NULL REFERENCES department
);
CREATE TABLE enrollment (
    student_id INT REFERENCES student,
    course_id  VARCHAR(8) REFERENCES course,
    semester   VARCHAR(10),
    grade      VARCHAR(2),
    PRIMARY KEY (student_id, course_id, semester)
);
INSERT INTO department VALUES (1,'Computer Science'),(2,'Electronics');
INSERT INTO student VALUES (101,'Aarav Sharma','aarav@uni.edu',1),(102,'Diya Patel','diya@uni.edu',1),(103,'Kabir Khan','kabir@uni.edu',2);
INSERT INTO course VALUES ('CS201','DBMS',4,1),('CS202','Operating Systems',4,1),('EC201','Digital Circuits',3,2);
INSERT INTO enrollment VALUES (101,'CS201','2026-ODD','A'),(102,'CS201','2026-ODD','B+'),(103,'EC201','2026-ODD','A');

-- EXTERNAL LEVEL: a separate view for each user group
CREATE VIEW faculty_view AS
    SELECT e.course_id, s.student_id, s.name, e.grade FROM enrollment e JOIN student s USING (student_id);
CREATE VIEW student_view AS
    SELECT s.student_id, s.name, c.title, e.semester, e.grade
    FROM student s JOIN enrollment e USING (student_id) JOIN course c USING (course_id);
CREATE VIEW exam_cell_view AS
    SELECT student_id, course_id, semester, grade FROM enrollment;
SELECT * FROM faculty_view ORDER BY course_id, student_id;
SELECT * FROM student_view WHERE student_id = 101;

-- LOGICAL DATA INDEPENDENCE: the schema changes, the old view still works
ALTER TABLE student ADD COLUMN phone VARCHAR(15);
SELECT * FROM faculty_view ORDER BY course_id, student_id;

-- PHYSICAL DATA INDEPENDENCE: storage changes, the query stays the same
CREATE INDEX idx_enrollment_course ON enrollment(course_id);
SELECT * FROM faculty_view WHERE course_id = 'CS201' ORDER BY student_id;
