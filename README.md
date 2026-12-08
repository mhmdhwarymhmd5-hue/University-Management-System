# 🎓 University Management System — SQL Server

![SQL Server](https://img.shields.io/badge/SQL%20Server-2016%2B-CC2927?logo=microsoftsqlserver&logoColor=white)
![T-SQL](https://img.shields.io/badge/Language-T--SQL-blue)
![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)

A relational database project built with **Microsoft SQL Server (T-SQL)** for managing a university's departments, students, instructors, courses, topics, enrollments and grades.

One script builds everything: the schema, constraints and indexes, realistic sample data, a guided tour of core SQL concepts, and finally views, stored procedures, a trigger and an audit table.

> All names and records in the sample data are fictional.

---

## 📑 Table of Contents

- [Features](#-features)
- [Tech Stack](#-tech-stack)
- [Project Structure](#-project-structure)
- [Database Schema](#-database-schema)
- [Advanced Database Objects](#-advanced-database-objects)
- [Getting Started](#-getting-started)
- [Usage Examples](#-usage-examples)
- [SQL Topics Covered](#-sql-topics-covered)
- [Sample Output](#-sample-output)
- [License](#-license)
- [Author](#-author)

---

## ✨ Features

**Data model**
- 8 normalized tables covering departments, students, instructors, courses, topics, enrollments, pay rates and grade history
- Many-to-many Student ↔ Course relationship through a junction table with a composite primary key
- Self-referencing relationship: a student can supervise other students
- Circular relationship between `Department` and `Instructor` (department manager), solved by adding the foreign key with `ALTER TABLE`

**Data integrity**
- Named `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE` and `CHECK` constraints
- Validation rules: student age 16–80, non-negative salary, positive course duration, grade 0–100
- Unicode-ready columns (`NVARCHAR`) so Arabic and other languages are supported

**Business logic**
- `usp_EnrollStudent` — enrolls a student only if the student and course exist and the student isn't already enrolled
- `usp_UpdateStudentGrade` — updates a grade only if it's within 0–100 and the enrollment exists
- Both procedures run inside transactions with `TRY/CATCH`, `THROW` and `XACT_ABORT`, so a failure never leaves half-written data
- Custom error codes (50001–50005) with clear messages

**Auditing**
- `trg_Stud_Course_GradeAudit` automatically logs every grade change (old grade, new grade, time, and who made it)
- Correctly handles multi-row updates and changes to/from `NULL`
- The audit table has no foreign keys on purpose, so history survives even if an enrollment is deleted

**Reporting**
- `vw_StudentTranscript` — each student's courses and grades
- `vw_DepartmentSummary` — each department, its manager and its number of students
- `vw_CoursePerformance` — enrollment count and average / highest / lowest grade per course

**Performance & safety**
- Non-clustered indexes on all foreign-key columns, including a covering index for course enrollments
- Safe to re-run: existing objects are dropped (in the right order) and recreated
- Destructive `DELETE` / `TRUNCATE` examples run only on separate demo tables

---

## 🛠 Tech Stack

- Microsoft SQL Server (tested on SQL Server Express 17.0)
- T-SQL
- SQL Server Management Studio (SSMS)

**Requirement:** SQL Server 2016 SP1 or later (the script uses `CREATE OR ALTER`).

---

## 📁 Project Structure

```
university-management-system-sql/
├── University_Management_System_SQL_Server.sql   # Main script: schema, data, queries, views, procedures, trigger
├── demo_queries.sql                               # Short demo: views, grade-audit trigger, row counts
├── screenshots/
│   └── results.png                                # Sample output
├── .gitignore
├── LICENSE
└── README.md
```

---

## 🗄 Database Schema

| Table | Description |
|-------|-------------|
| `Department` | Departments, their locations and managers |
| `Student` | Students, with their department and an optional supervisor (self-reference) |
| `Instructor` | Instructors with salary, bonus and hourly rate |
| `Course` | Courses offered by each department |
| `Topic` | Topics that belong to a course |
| `Stud_Course` | Junction table for Student ↔ Course enrollments; stores the grade |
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

---

## ⚙️ Advanced Database Objects

| Type | Name | Purpose |
|------|------|---------|
| View | `vw_StudentTranscript` | Student names with their courses and grades |
| View | `vw_DepartmentSummary` | Each department, its manager and student count |
| View | `vw_CoursePerformance` | Enrollment count and average / highest / lowest grade per course |
| Procedure | `usp_EnrollStudent` | Enrolls a student in a course with validation and a transaction |
| Procedure | `usp_UpdateStudentGrade` | Updates a grade (0–100) with validation and a transaction |
| Trigger | `trg_Stud_Course_GradeAudit` | Logs every grade change into `GradeAudit` |
| Indexes | `IX_*` | Non-clustered indexes on the foreign-key columns |

### Error Codes

| Code | Raised by | Meaning |
|------|-----------|---------|
| 50001 | `usp_EnrollStudent` | Student ID does not exist |
| 50002 | `usp_EnrollStudent` | Course ID does not exist |
| 50003 | `usp_EnrollStudent` | Student is already enrolled in this course |
| 50004 | `usp_UpdateStudentGrade` | Grade must be between 0 and 100 |
| 50005 | `usp_UpdateStudentGrade` | Enrollment record was not found |

---

## 🚀 Getting Started

1. Clone the repository:
   ```bash
   git clone https://github.com/<your-username>/university-management-system-sql.git
   ```
2. Open **SQL Server Management Studio (SSMS)** and connect to your server.
3. Open `University_Management_System_SQL_Server.sql`.
4. Press **Execute** (F5). The database `UniversityManagementDB` is created automatically if it doesn't exist.
5. *(Optional)* Open `demo_queries.sql`, select a block and press F5 to try the views and the grade-audit trigger.

---

## 💡 Usage Examples

```sql
USE UniversityManagementDB;

-- Enroll student 10 in course 5
EXEC dbo.usp_EnrollStudent @StudentID = 10, @CourseID = 5;

-- Update a grade (the trigger logs the change automatically)
EXEC dbo.usp_UpdateStudentGrade @StudentID = 10, @CourseID = 5, @NewGrade = 85;

-- See the grade history
SELECT * FROM dbo.GradeAudit ORDER BY Audit_ID DESC;

-- Reports
SELECT * FROM dbo.vw_StudentTranscript ORDER BY St_ID, Crs_Name;
SELECT * FROM dbo.vw_DepartmentSummary ORDER BY StudentCount DESC;
SELECT * FROM dbo.vw_CoursePerformance ORDER BY AverageGrade DESC;
```

Trying invalid input shows the validation at work:

```sql
EXEC dbo.usp_UpdateStudentGrade @StudentID = 1, @CourseID = 1, @NewGrade = 150;
-- Msg 50004: Grade must be between 0 and 100.
```

---

## 📚 SQL Topics Covered

The main script is organized into numbered sections, so it also works as a learning reference:

1. Creating the database, tables and indexes
2. Inserting sample data
3. `SELECT`, column aliases and `NULL` filtering
4. `INSERT` variations and `SELECT INTO` (copying data, creating an empty table from a structure)
5. `UPDATE`, including an update filtered by a related table (`EXISTS`)
6. `DELETE` vs `TRUNCATE` and reseeding `IDENTITY`
7. `ISNULL`, `COALESCE`, `NULLIF`
8. `OR`, `IN` and `LIKE` patterns
9. Joins: `INNER`, `LEFT`, `RIGHT` and self join
10. `GROUP BY` and `HAVING`
11. Subqueries and `EXISTS`
12. `TOP`, `TOP WITH TIES` and random sampling
13. Set operators: `UNION`, `UNION ALL`, `INTERSECT`, `EXCEPT`
14. Realistic reports (transcript, department summary, course performance)
15. Views, stored procedures, trigger and audit table
16. Final record-count checks

---

## 📸 Sample Output

Department summary view, a grade change recorded by the trigger, and the row count of every table:

![Query results](screenshots/results.png)

---

## 📄 License

This project is licensed under the MIT License. See [LICENSE](LICENSE).

---

## 👤 Author

**Mohamed Hawari** — Computer Science & AI student, Sohag National University

If you found this project useful, consider giving it a ⭐
