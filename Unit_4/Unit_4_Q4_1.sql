-- ============================================================
-- Name            : Anuj Singh
-- Roll Number     : RU-25-10332
-- Unit Number     : 4
-- Question Number : 4.1
-- Practical Title : Functional Dependency and Candidate-Key Analyzer
-- Database        : PostgreSQL (run with psql)
-- ============================================================
DROP SCHEMA IF EXISTS q41 CASCADE;
CREATE SCHEMA q41;
SET search_path TO q41;
-- Closure calculations and justification: see Unit_4_Q4_1_notes.md
CREATE TABLE university_record (
    student_id INT, student_name TEXT, dept_id INT, dept_name TEXT,
    course_id TEXT, course_name TEXT, faculty_id INT, faculty_name TEXT, grade TEXT,
    PRIMARY KEY (student_id, course_id)
);
INSERT INTO university_record VALUES
(1,'Aarav',10,'CSE','CS201','DBMS',501,'Prof. Nair','A'),
(1,'Aarav',10,'CSE','CS202','OS',502,'Prof. Paul','B'),
(2,'Diya',10,'CSE','CS201','DBMS',501,'Prof. Nair','O'),
(3,'Kabir',20,'ECE','EC101','Electronics',503,'Prof. Sen','A');

CREATE TABLE fd (lhs TEXT[], rhs TEXT[]);
INSERT INTO fd VALUES
('{student_id}','{student_name,dept_id}'),
('{dept_id}','{dept_name}'),
('{course_id}','{course_name,faculty_id}'),
('{faculty_id}','{faculty_name}'),
('{student_id,course_id}','{grade}');

-- Attribute closure: keep applying FDs until nothing new is added
CREATE FUNCTION closure(attrs TEXT[]) RETURNS TEXT[] LANGUAGE plpgsql AS $$
DECLARE result TEXT[] := attrs; old_size INT; f RECORD;
BEGIN
    LOOP
        old_size := cardinality(result);
        FOR f IN SELECT * FROM q41.fd LOOP
            IF f.lhs <@ result THEN
                SELECT array_agg(DISTINCT a ORDER BY a) INTO result FROM unnest(result || f.rhs) AS a;
            END IF;
        END LOOP;
        EXIT WHEN cardinality(result) = old_size;
    END LOOP;
    RETURN result;
END $$;

SELECT closure('{student_id}') AS student_id_closure;
SELECT closure('{course_id}') AS course_id_closure;
SELECT closure('{dept_id}') AS dept_id_closure;
SELECT closure('{faculty_id}') AS faculty_id_closure;
SELECT closure('{student_id,course_id}') AS key_closure,
       cardinality(closure('{student_id,course_id}')) = 9 AS is_super_key;

-- Data check: this must return no rows if student_id -> student_name holds
SELECT student_id FROM university_record GROUP BY student_id HAVING COUNT(DISTINCT student_name) > 1;
