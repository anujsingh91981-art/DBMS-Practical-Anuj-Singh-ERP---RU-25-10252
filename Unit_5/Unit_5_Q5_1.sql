-- ============================================================
-- Name            : Anuj Singh
-- Roll Number     : RU-25-10332
-- Unit Number     : 5
-- Question Number : 5.1
-- Practical Title : PL/pgSQL Stored Procedure and Function Toolkit
-- Database        : PostgreSQL (run with psql)
-- ============================================================
DROP SCHEMA IF EXISTS q51 CASCADE;
CREATE SCHEMA q51;
SET search_path TO q51;
CREATE TABLE employee (
    emp_id INT PRIMARY KEY, name TEXT NOT NULL, dept TEXT NOT NULL,
    basic NUMERIC(10,2) NOT NULL, allowances NUMERIC(10,2) NOT NULL DEFAULT 0, deductions NUMERIC(10,2) NOT NULL DEFAULT 0
);
CREATE TABLE salary_transaction (
    txn_id SERIAL PRIMARY KEY, emp_id INT NOT NULL REFERENCES employee, pay_month DATE NOT NULL,
    net_salary NUMERIC(10,2) NOT NULL, UNIQUE (emp_id, pay_month)
);
INSERT INTO employee VALUES (1,'Amit','IT',40000,8000,3000),(2,'Sara','IT',50000,10000,4000),
(3,'John','HR',35000,5000,2000),(4,'Bad Data','IT',1000,0,5000);

CREATE FUNCTION net_salary(p_basic NUMERIC, p_allow NUMERIC, p_deduct NUMERIC)
RETURNS NUMERIC LANGUAGE plpgsql AS $$
BEGIN
    IF p_basic IS NULL OR p_basic < 0 OR p_allow < 0 OR p_deduct < 0 THEN
        RAISE EXCEPTION 'Invalid salary input';
    END IF;
    IF p_basic + p_allow < p_deduct THEN
        RAISE EXCEPTION 'Deductions exceed gross pay';
    END IF;
    RETURN p_basic + p_allow - p_deduct;
END $$;

CREATE PROCEDURE process_payroll(p_dept TEXT, p_month DATE)
LANGUAGE plpgsql AS $$
DECLARE
    cur CURSOR FOR SELECT * FROM q51.employee WHERE dept = p_dept ORDER BY emp_id;
    r q51.employee%ROWTYPE;
    done INT := 0;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM q51.employee WHERE dept = p_dept) THEN
        RAISE EXCEPTION 'No employees in department %', p_dept;
    END IF;
    OPEN cur;
    LOOP
        FETCH cur INTO r;
        EXIT WHEN NOT FOUND;
        BEGIN
            INSERT INTO q51.salary_transaction (emp_id, pay_month, net_salary)
            VALUES (r.emp_id, p_month, q51.net_salary(r.basic, r.allowances, r.deductions));
            done := done + 1;
        EXCEPTION
            WHEN unique_violation THEN RAISE NOTICE '% already paid for %', r.name, p_month;
            WHEN raise_exception THEN RAISE NOTICE 'Skipped %: %', r.name, SQLERRM;
        END;
    END LOOP;
    CLOSE cur;
    RAISE NOTICE 'Processed % employee(s)', done;
END $$;

-- Valid tests
SELECT net_salary(40000,8000,3000) AS net;
CALL process_payroll('IT','2026-12-01');
SELECT * FROM salary_transaction ORDER BY txn_id;

-- Invalid tests
CALL process_payroll('IT','2026-12-01');       -- duplicate month (notices)
CALL process_payroll('Sales','2026-12-01');    -- ERROR: no such department
SELECT net_salary(-1,0,0);                     -- ERROR: invalid input
