# 2.1 Campus Placement ER Model

**Anuj Singh | RU-25-10332**

```mermaid
erDiagram
  DEPARTMENT ||--o{ STUDENT : has
  STUDENT ||--o{ STUDENT_SKILL : possesses
  COMPANY ||--o{ JOB : offers
  STUDENT ||--o{ APPLICATION : submits
  JOB ||--o{ APPLICATION : receives
  APPLICATION ||--o{ INTERVIEW : schedules
  DEPARTMENT { int dept_id PK
    string dept_name }
  STUDENT { int student_id PK
    string first_name
    string last_name
    date dob
    decimal cgpa
    int dept_id FK }
  STUDENT_SKILL { int student_id PK
    string skill PK }
  COMPANY { int company_id PK
    string name
    string city }
  JOB { int job_id PK
    int company_id FK
    string title
    decimal package_lpa
    decimal min_cgpa }
  APPLICATION { int application_id PK
    int student_id FK
    int job_id FK
    date applied_on
    string status }
  INTERVIEW { int application_id PK
    int round_no PK
    date held_on
    string result }
```

## Attribute types
- **Key:** student_id, dept_id, company_id, job_id, application_id
- **Composite:** name (first_name, last_name)
- **Multivalued:** skills
- **Derived:** age (from dob)

## Participation
- Total: every Student belongs to a Department, every Job to a Company, every Application to one Student and one Job, every Interview to an Application.
- Partial: a Department, Company, Student, Job or Application may have no related rows yet.

Student and Job are many-to-many, resolved by the associative entity **Application**. Interview is a weak entity identified by (application_id, round_no).
