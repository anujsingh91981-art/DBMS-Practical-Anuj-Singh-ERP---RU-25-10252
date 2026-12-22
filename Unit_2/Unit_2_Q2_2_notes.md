# 2.2 Keys and Integrity Constraints

**Anuj Singh | RU-25-10332**

| Relation | Candidate keys | Primary key | Foreign keys |
|---|---|---|---|
| student | student_id; roll_no; email | student_id | none |
| subject | subject_id; code | subject_id | none |
| exam | exam_id; (subject_id, exam_date) | exam_id | subject_id |
| question | question_id; (exam_id, question_no) | question_id | exam_id |
| student_response | (student_id, question_id) | same | student_id, question_id |

- **Domain:** options must be A to D; marks must be positive.
- **Entity:** a primary key is unique and not NULL.
- **Referential:** a foreign key must match an existing row.

The script ends with six invalid statements. Each is rejected for the reason written beside it.
