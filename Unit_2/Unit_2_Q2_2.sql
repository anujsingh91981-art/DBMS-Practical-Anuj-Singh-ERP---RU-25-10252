-- ============================================================
-- Name            : Anuj Singh
-- Roll Number     : RU-25-10332
-- Unit Number     : 2
-- Question Number : 2.2
-- Practical Title : Relational Model, Keys and Integrity Constraints
-- Database        : PostgreSQL (run with psql)
-- ============================================================
DROP SCHEMA IF EXISTS q22 CASCADE;
CREATE SCHEMA q22;
SET search_path TO q22;
-- Candidate keys and constraint explanation: see Unit_2_Q2_2_notes.md
CREATE TABLE student (
    student_id INT PRIMARY KEY,
    roll_no    VARCHAR(15) NOT NULL UNIQUE,
    name       VARCHAR(60) NOT NULL,
    email      VARCHAR(80) NOT NULL UNIQUE
);
CREATE TABLE subject (
    subject_id INT PRIMARY KEY,
    code       VARCHAR(10) NOT NULL UNIQUE,
    title      VARCHAR(60) NOT NULL
);
CREATE TABLE exam (
    exam_id    INT PRIMARY KEY,
    subject_id INT NOT NULL REFERENCES subject,
    exam_date  DATE NOT NULL,
    max_marks  INT NOT NULL CHECK (max_marks > 0),
    UNIQUE (subject_id, exam_date)
);
CREATE TABLE question (
    question_id    INT PRIMARY KEY,
    exam_id        INT NOT NULL REFERENCES exam ON DELETE CASCADE,
    question_no    INT NOT NULL,
    body           TEXT NOT NULL,
    correct_option CHAR(1) NOT NULL CHECK (correct_option IN ('A','B','C','D')),
    marks          INT NOT NULL CHECK (marks > 0),
    UNIQUE (exam_id, question_no)
);
CREATE TABLE student_response (
    student_id    INT REFERENCES student,
    question_id   INT REFERENCES question,
    chosen_option CHAR(1) CHECK (chosen_option IN ('A','B','C','D')),
    PRIMARY KEY (student_id, question_id)
);
INSERT INTO student VALUES (1,'R001','Neha Singh','neha@exam.edu'),(2,'R002','Arjun Roy','arjun@exam.edu');
INSERT INTO subject VALUES (1,'CS201','DBMS');
INSERT INTO exam VALUES (1,1,'2026-12-10',4);
INSERT INTO question VALUES (1,1,1,'Which command removes a table?','B',2),(2,1,2,'Which key uniquely identifies a row?','A',2);
INSERT INTO student_response VALUES (1,1,'B'),(1,2,'A'),(2,1,'C'),(2,2,'A');

SELECT s.name, SUM(CASE WHEN r.chosen_option = q.correct_option THEN q.marks ELSE 0 END) AS score
FROM student_response r JOIN student s USING (student_id) JOIN question q USING (question_id)
GROUP BY s.student_id, s.name ORDER BY s.student_id;

-- INVALID CASES: every statement below must raise an ERROR
INSERT INTO student VALUES (1,'R003','Duplicate Id','dup@exam.edu');   -- entity integrity
INSERT INTO student VALUES (NULL,'R004','No Key','nokey@exam.edu');    -- entity integrity
INSERT INTO student_response VALUES (99,1,'A');                        -- referential integrity
INSERT INTO student_response VALUES (1,1,'B');                         -- duplicate response
UPDATE student_response SET chosen_option = 'Z' WHERE student_id = 1;  -- domain constraint
UPDATE exam SET subject_id = 50 WHERE exam_id = 1;                     -- referential integrity
