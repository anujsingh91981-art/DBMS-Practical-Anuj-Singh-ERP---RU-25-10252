# 4.1 Functional Dependencies and Keys

**Anuj Singh | RU-25-10332**

## Functional dependencies
1. student_id → student_name, dept_id
2. dept_id → dept_name
3. course_id → course_name, faculty_id (assumes one faculty member per course)
4. faculty_id → faculty_name
5. student_id, course_id → grade

## Closures
- {student_id}+ = {student_id, student_name, dept_id, dept_name}
- {course_id}+ = {course_id, course_name, faculty_id, faculty_name}
- {dept_id}+ = {dept_id, dept_name}
- {faculty_id}+ = {faculty_id, faculty_name}
- {student_id, course_id}+ = all 9 attributes

## Keys
student_id and course_id appear on no right-hand side, so every key must contain both. Together they determine everything, so **(student_id, course_id) is the only candidate key** and is chosen as the primary key. A super key is any superset of it, such as (student_id, course_id, grade).

## Problem dependencies
- **Partial:** student_id → student_name, dept_id; course_id → course_name, faculty_id
- **Transitive:** student_id → dept_id → dept_name; course_id → faculty_id → faculty_name
