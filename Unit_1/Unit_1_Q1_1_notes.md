# 1.1 University Database Blueprint

**Anuj Singh | RU-25-10332**

## Users
| User | Responsibility | Data required |
|---|---|---|
| Administrator | Accounts, security, backup, schema changes | All tables, user roles |
| Faculty | Teach courses, enter grades | Courses, enrolled students, grades |
| Student | Enrol, view results | Own profile, courses, grades |
| Examination cell | Verify and publish results | Enrolments, grades |

## Three-schema architecture
```mermaid
flowchart TB
  F[Faculty view] --> C
  S[Student view] --> C
  E[Exam cell view] --> C
  C[Conceptual level: Department, Student, Course, Enrollment] --> I[Internal level: files, pages, indexes]
```

## Data independence
- **Logical:** the conceptual schema can change without changing user views. Adding `student.phone` leaves `faculty_view` working.
- **Physical:** storage can change without changing the conceptual schema or queries. Adding an index on `enrollment.course_id` needs no query change.
