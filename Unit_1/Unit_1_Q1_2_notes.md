# 1.2 Clinic Database

**Anuj Singh | RU-25-10332**

## Data dictionary
| Table | Attribute | Type | Constraint / meaning |
|---|---|---|---|
| patient | patient_id | SERIAL | PK |
| patient | name, dob, phone | VARCHAR, DATE, VARCHAR | required; phone unique |
| doctor | doctor_id | SERIAL | PK |
| doctor | name, specialization, fee | VARCHAR, VARCHAR, NUMERIC | required; fee >= 0 |
| appointment | appt_id | SERIAL | PK |
| appointment | patient_id, doctor_id | INT | FKs |
| appointment | appt_time, status | TIMESTAMP, VARCHAR | one doctor per time slot |
| prescription | prescription_id, appt_id | SERIAL, INT | PK, FK |
| prescription | medicine, dosage, days | VARCHAR, VARCHAR, INT | days > 0 |
| bill | bill_id, appt_id | SERIAL, INT | PK, unique FK |
| bill | amount, paid | NUMERIC, BOOLEAN | amount >= 0 |

## Schema vs instance
The **schema** is the structure (tables, columns, constraints) and changes rarely. The **instance** is the data stored at a given moment, such as the patient "Riya Verma", and changes often.

## Why a DBMS instead of files
- **Redundancy:** patient details are stored once and referenced by key.
- **Consistency:** constraints reject bad data, such as a double booking.
- **Concurrency:** transactions and locks protect simultaneous users.
- **Recovery:** rollback and write-ahead logging restore a consistent state after failure.
