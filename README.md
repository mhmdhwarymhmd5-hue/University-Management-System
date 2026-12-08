# University Management System (SQL Server)

A relational database project built with **Microsoft SQL Server (T-SQL)** for managing university departments, students, instructors, courses, topics, enrollments and grades.

A single script creates the schema and indexes, inserts sample data, walks through core SQL concepts, and finishes with views, stored procedures and a trigger.

> All names and records in the sample data are fictional.

## Tech Stack

- Microsoft SQL Server (tested on SQL Server Express 17.0)
- T-SQL
- SQL Server Management Studio (SSMS)

**Requirement:** SQL Server 2016 SP1 or later (the script uses `CREATE OR ALTER`).

## Database Schema

| Table | Description |
|-------|-------------|
| `Department` | Departments, their locations and managers |
| `Student` | Students, with department and an optional supervisor (self-reference) |
| `Instructor` | Instructors with salary, bonus and hourly rate |
| `Course` | Courses offered by each department |
| `Topic` | Topics that belong to a course |
| `Stud_Course` | Junction table for the many-to-many Student ↔ Course relationship, stores the grade |
| `PayRates` | Standalone pay-rate and overtime reference table |
| `GradeAudit` | History of grade changes, filled automatically by a trigger |

### ER Diagram

```mermaid
erDiagram
    Department ||--o{ Student : has
    Department ||--o{ Instructor : employs
    Department ||--o{ Course : offers
    Instructor |o--o{ Department : manages
    Student |o--o{ Student : supervises
    Course ||--o{ Topic : contains
    Student ||--o{ Stud_Course : enrolls
    Course ||--o{ Stud_Course : has
```

`GradeAudit` has no foreign keys on purpose, so the audit history is kept even if an enrollment is deleted.

## Advanced Database Objects

| Type | Name | Purpose |
|------|------|---------|
| View | `vw_StudentTranscript` | Student names with their courses and grades |
| View | `vw_DepartmentSummary` | Each department, its manager and student count |
| View | `vw_CoursePerformance` | Enrollment count and average / highest / lowest grade per course |
| Procedure | `usp_EnrollStudent` | Enrolls a student in a course with validation and a transaction |
| Procedure | `usp_UpdateStudentGrade` | Updates a grade (0–100) with validation and a transaction |
| Trigger | `trg_Stud_Course_GradeAudit` | Logs every grade change into `GradeAudit` (handles multi-row updates) |
| Indexes | `IX_*` | Non-clustered indexes on the foreign-key columns |

## Key Design Points

- Primary keys with `IDENTITY` and named constraints
- Foreign keys, including a circular relationship between `Department` and `Instructor` (manager), handled with `ALTER TABLE`
- `CHECK` constraints (student age, salary, course duration, grade range 0–100)
- Composite primary key on the junction table
- Error handling with `TRY/CATCH`, `THROW`, `XACT_ABORT` and transactions
- Safe re-runs: the script drops existing tables before recreating them

## SQL Topics Covered

1. Creating the database and tables (+ indexes)
2. Inserting sample data
3. `SELECT`, aliases and `NULL` filtering
4. `INSERT` variations (`INSERT ... SELECT`, `SELECT INTO`)
5. `UPDATE` and `UPDATE` with a join condition
6. `DELETE` vs `TRUNCATE`
7. `ISNULL`, `COALESCE`, `NULLIF`
8. `OR`, `IN`, `LIKE`
9. Joins
10. `GROUP BY` and `HAVING`
11. Subqueries
12. `TOP` and `TOP WITH TIES`
13. Set operators (`UNION`, `INTERSECT`, `EXCEPT`)
14. Realistic project reports
15. Views, stored procedures, trigger and audit table
16. Final record-count checks

## How to Run

1. Open **SQL Server Management Studio (SSMS)**.
2. Open `University_Management_System_SQL_Server.sql`.
3. Click **Execute** (F5). The database `UniversityManagementDB` is created automatically if it doesn't exist.
4. Optionally open `demo_queries.sql`, select a block and press F5 to try the views and the grade-audit trigger.

> The `DELETE` / `TRUNCATE` examples run only on separate demo tables, so the main tables are not affected.

## Sample Output

Department summary view, a grade change recorded by the trigger, and the final row counts:

![Query results](screenshots/results.png)

## License

This project is licensed under the MIT License. See [LICENSE](LICENSE).

## Author

**Mohamed Hawari**, Computer Science & AI student
