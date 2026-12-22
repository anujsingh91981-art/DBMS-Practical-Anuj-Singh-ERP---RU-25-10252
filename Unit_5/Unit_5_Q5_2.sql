-- ============================================================
-- Name            : Anuj Singh
-- Roll Number     : RU-25-10332
-- Unit Number     : 5
-- Question Number : 5.2
-- Practical Title : Automated Audit Trail Using Triggers
-- Database        : PostgreSQL (run with psql)
-- ============================================================
DROP SCHEMA IF EXISTS q52 CASCADE;
CREATE SCHEMA q52;
SET search_path TO q52;
-- Run as a superuser (e.g. postgres) because this script creates roles.
DROP ROLE IF EXISTS q52_admin, q52_inventory, q52_auditor;

CREATE TABLE product (
    product_id INT PRIMARY KEY, name TEXT NOT NULL,
    price NUMERIC(10,2) NOT NULL CHECK (price > 0), stock INT NOT NULL CHECK (stock >= 0)
);
CREATE TABLE product_audit (
    audit_id SERIAL PRIMARY KEY, product_id INT NOT NULL, operation TEXT NOT NULL,
    old_price NUMERIC(10,2), new_price NUMERIC(10,2), old_stock INT, new_stock INT,
    changed_at TIMESTAMPTZ NOT NULL DEFAULT now(), changed_by TEXT NOT NULL
);

-- SECURITY DEFINER: users can cause audit rows but cannot write them directly
CREATE FUNCTION audit_product() RETURNS TRIGGER
LANGUAGE plpgsql SECURITY DEFINER SET search_path = q52, pg_temp AS $$
DECLARE who TEXT := COALESCE(NULLIF(current_setting('role'),'none'), session_user);
BEGIN
    IF TG_OP = 'DELETE' THEN
        INSERT INTO product_audit (product_id,operation,old_price,old_stock,changed_by)
        VALUES (OLD.product_id,TG_OP,OLD.price,OLD.stock,who);
    ELSIF OLD.price IS DISTINCT FROM NEW.price OR OLD.stock IS DISTINCT FROM NEW.stock THEN
        INSERT INTO product_audit (product_id,operation,old_price,new_price,old_stock,new_stock,changed_by)
        VALUES (OLD.product_id,TG_OP,OLD.price,NEW.price,OLD.stock,NEW.stock,who);
    END IF;
    RETURN NULL;
END $$;

CREATE TRIGGER trg_product_audit AFTER UPDATE OR DELETE ON product
FOR EACH ROW EXECUTE FUNCTION audit_product();

INSERT INTO product VALUES (1,'Pen',10,100),(2,'Bag',800,20),(3,'Bottle',250,50);

CREATE ROLE q52_admin;
CREATE ROLE q52_inventory;
CREATE ROLE q52_auditor;
GRANT USAGE ON SCHEMA q52 TO q52_admin, q52_inventory, q52_auditor;
GRANT SELECT, INSERT, UPDATE, DELETE ON product TO q52_admin;
GRANT SELECT ON product_audit TO q52_admin, q52_auditor;
GRANT SELECT ON product TO q52_inventory, q52_auditor;
GRANT UPDATE (price, stock) ON product TO q52_inventory;

SET ROLE q52_inventory;
UPDATE product SET stock = 90 WHERE product_id = 1;   -- permitted
DELETE FROM product WHERE product_id = 2;             -- denied (ERROR)
RESET ROLE;

SET ROLE q52_auditor;
SELECT * FROM product_audit;                          -- permitted
UPDATE product SET price = 1 WHERE product_id = 1;    -- denied (ERROR)
DELETE FROM product_audit;                            -- denied (ERROR)
RESET ROLE;

SET ROLE q52_admin;
UPDATE product SET price = 275 WHERE product_id = 3;  -- permitted
DELETE FROM product WHERE product_id = 2;             -- permitted
RESET ROLE;

SELECT audit_id, product_id, operation, old_price, new_price, old_stock, new_stock, changed_by, changed_at
FROM product_audit ORDER BY audit_id;
