/*
============================================================
 UNIVERSITY MANAGEMENT SYSTEM
 SQL Server Practical Project
============================================================
Purpose:
  A relational database for managing university departments,
  students, instructors, courses, topics, enrollments and grades.

How to run:
  1) Open SQL Server Management Studio (SSMS).
  2) Open this file.
  3) Execute the script in sections, from top to bottom.
  4) The database is created if it does not already exist.

Notes:
  - This is a learning project. Sample names and records are fictional.
  - The script uses SQL Server / T-SQL syntax.
  - Destructive examples (DELETE / TRUNCATE) are isolated in demo tables.
============================================================
*/

------------------------------------------------------------
-- 0. CREATE AND SELECT THE DATABASE
------------------------------------------------------------
IF DB_ID(N'UniversityManagementDB') IS NULL
BEGIN
    CREATE DATABASE UniversityManagementDB;
END;
GO

USE UniversityManagementDB;
GO

------------------------------------------------------------
-- 1. CREATE TABLES
------------------------------------------------------------

-- Department: one department can have many students,
-- instructors and courses.
-- Department and Instructor reference each other, so remove the
-- manager foreign key before dropping either table on a rerun.
IF OBJECT_ID(N'dbo.Department', N'U') IS NOT NULL
   AND EXISTS
   (
       SELECT 1 FROM sys.foreign_keys
       WHERE name = N'FK_Department_Manager'
         AND parent_object_id = OBJECT_ID(N'dbo.Department')
   )
    ALTER TABLE dbo.Department DROP CONSTRAINT FK_Department_Manager;

IF OBJECT_ID(N'dbo.Stud_Course', N'U') IS NOT NULL DROP TABLE dbo.Stud_Course;
IF OBJECT_ID(N'dbo.Topic', N'U') IS NOT NULL DROP TABLE dbo.Topic;
IF OBJECT_ID(N'dbo.Course', N'U') IS NOT NULL DROP TABLE dbo.Course;
IF OBJECT_ID(N'dbo.Student', N'U') IS NOT NULL DROP TABLE dbo.Student;
IF OBJECT_ID(N'dbo.Instructor', N'U') IS NOT NULL DROP TABLE dbo.Instructor;
IF OBJECT_ID(N'dbo.PayRates', N'U') IS NOT NULL DROP TABLE dbo.PayRates;
IF OBJECT_ID(N'dbo.GradeAudit', N'U') IS NOT NULL DROP TABLE dbo.GradeAudit;
IF OBJECT_ID(N'dbo.Department', N'U') IS NOT NULL DROP TABLE dbo.Department;
GO

CREATE TABLE dbo.Department
(
    Dept_ID       INT IDENTITY(1,1) CONSTRAINT PK_Department PRIMARY KEY,
    Dept_Name     NVARCHAR(100) NOT NULL CONSTRAINT UQ_Department_Name UNIQUE,
    Dept_Location NVARCHAR(100) NULL,
    Dept_Manager  INT NULL
);
GO

CREATE TABLE dbo.Student
(
    St_ID      INT IDENTITY(1,1) CONSTRAINT PK_Student PRIMARY KEY,
    St_FName   NVARCHAR(50) NOT NULL,
    St_LName   NVARCHAR(50) NOT NULL,
    St_Age     TINYINT NULL,
    St_Address NVARCHAR(150) NULL,
    Dept_ID    INT NOT NULL,
    St_Super   INT NULL,
    CONSTRAINT CK_Student_Age CHECK (St_Age IS NULL OR St_Age BETWEEN 16 AND 80),
    CONSTRAINT FK_Student_Department FOREIGN KEY (Dept_ID)
        REFERENCES dbo.Department(Dept_ID),
    CONSTRAINT FK_Student_Supervisor FOREIGN KEY (St_Super)
        REFERENCES dbo.Student(St_ID)
);
GO

CREATE TABLE dbo.Instructor
(
    Ins_ID    INT IDENTITY(1,1) CONSTRAINT PK_Instructor PRIMARY KEY,
    Ins_Name  NVARCHAR(100) NOT NULL,
    Dept_ID   INT NOT NULL,
    Salary    DECIMAL(10,2) NULL,
    Bonus     DECIMAL(10,2) NULL,
    Hour_Rate DECIMAL(8,2) NULL,
    CONSTRAINT CK_Instructor_Salary CHECK (Salary IS NULL OR Salary >= 0),
    CONSTRAINT FK_Instructor_Department FOREIGN KEY (Dept_ID)
        REFERENCES dbo.Department(Dept_ID)
);
GO

-- Add the manager relationship after Instructor exists.
ALTER TABLE dbo.Department
ADD CONSTRAINT FK_Department_Manager
FOREIGN KEY (Dept_Manager) REFERENCES dbo.Instructor(Ins_ID);
GO

CREATE TABLE dbo.Course
(
    Crs_ID       INT IDENTITY(1,1) CONSTRAINT PK_Course PRIMARY KEY,
    Crs_Name     NVARCHAR(100) NOT NULL,
    Crs_Duration INT NULL,
    Dept_ID      INT NOT NULL,
    CONSTRAINT CK_Course_Duration CHECK (Crs_Duration IS NULL OR Crs_Duration > 0),
    CONSTRAINT FK_Course_Department FOREIGN KEY (Dept_ID)
        REFERENCES dbo.Department(Dept_ID)
);
GO

CREATE TABLE dbo.Topic
(
    Top_ID   INT IDENTITY(1,1) CONSTRAINT PK_Topic PRIMARY KEY,
    Top_Name NVARCHAR(100) NOT NULL,
    Crs_ID   INT NOT NULL,
    CONSTRAINT FK_Topic_Course FOREIGN KEY (Crs_ID)
        REFERENCES dbo.Course(Crs_ID)
);
GO

-- Junction table: Student <-> Course is a many-to-many relationship.
CREATE TABLE dbo.Stud_Course
(
    St_ID  INT NOT NULL,
    Crs_ID INT NOT NULL,
    Grade  DECIMAL(5,2) NULL,
    CONSTRAINT PK_Stud_Course PRIMARY KEY (St_ID, Crs_ID),
    CONSTRAINT CK_Stud_Course_Grade CHECK (Grade IS NULL OR Grade BETWEEN 0 AND 100),
    CONSTRAINT FK_Stud_Course_Student FOREIGN KEY (St_ID)
        REFERENCES dbo.Student(St_ID),
    CONSTRAINT FK_Stud_Course_Course FOREIGN KEY (Crs_ID)
        REFERENCES dbo.Course(Crs_ID)
);
GO

CREATE TABLE dbo.PayRates
(
    PayRate_ID INT IDENTITY(1,1) CONSTRAINT PK_PayRates PRIMARY KEY,
    Hour_Rate  DECIMAL(8,2) NOT NULL,
    Overtime   DECIMAL(5,2) NOT NULL
);
GO

------------------------------------------------------------
-- 1B. INDEXES
------------------------------------------------------------
-- Primary keys and UNIQUE constraints already create indexes.
-- These indexes support common foreign-key joins and filters.
CREATE NONCLUSTERED INDEX IX_Student_Dept_ID
    ON dbo.Student (Dept_ID);

CREATE NONCLUSTERED INDEX IX_Instructor_Dept_ID
    ON dbo.Instructor (Dept_ID);

CREATE NONCLUSTERED INDEX IX_Course_Dept_ID
    ON dbo.Course (Dept_ID);

CREATE NONCLUSTERED INDEX IX_Topic_Crs_ID
    ON dbo.Topic (Crs_ID);

CREATE NONCLUSTERED INDEX IX_Stud_Course_Crs_ID
    ON dbo.Stud_Course (Crs_ID)
    INCLUDE (St_ID, Grade);
GO

------------------------------------------------------------
-- 2. INSERT SAMPLE DATA
------------------------------------------------------------

-- Insert departments first because other tables reference them.
INSERT INTO dbo.Department (Dept_Name, Dept_Location)
VALUES
(N'Computer Science', N'Building A'),
(N'Information Systems', N'Building B'),
(N'Artificial Intelligence', N'Building C'),
(N'Cybersecurity', N'Building D');

-- Multi-row INSERT into Instructor.
INSERT INTO dbo.Instructor (Ins_Name, Dept_ID, Salary, Bonus, Hour_Rate)
VALUES
(N'Ahmed Hassan', 1, 18000, 2000, 150),
(N'Mona Ali',     1, 20000, NULL, 175),
(N'Sara Mahmoud', 2, 16500, 1500, NULL),
(N'Omar Samir',   3, 22000, 2500, 200),
(N'Nour Adel',    4, NULL, 1000, 180);

-- Assign department managers after instructors have been inserted.
UPDATE dbo.Department SET Dept_Manager = 1 WHERE Dept_ID = 1;
UPDATE dbo.Department SET Dept_Manager = 3 WHERE Dept_ID = 2;
UPDATE dbo.Department SET Dept_Manager = 4 WHERE Dept_ID = 3;
UPDATE dbo.Department SET Dept_Manager = 5 WHERE Dept_ID = 4;

INSERT INTO dbo.Student (St_FName, St_LName, St_Age, St_Address, Dept_ID, St_Super)
VALUES
(N'Mohamed', N'Hawary', 20, N'Sohag',       1, NULL),
(N'Ahmed',   N'Khaled', 21, N'Cairo',       1, 1),
(N'Mariam',  N'Said',   19, N'Giza',        2, 1),
(N'Youssef', N'Adel',   22, N'Sohag',       3, 2),
(N'Farah',   N'Mostafa',20, N'Alexandria',  4, 2),
(N'Omar',    N'Fathy',  23, N'Cairo',       1, 1),
(N'Yara',    N'Ashraf', 18, NULL,           2, 3),
(N'Ziad',    N'Tarek',  21, N'Sohag',       3, 4),
(N'Salma',   N'Ramy',   20, N'Giza',        4, 5),
(N'Adam',    N'Wael',   NULL, N'Cairo',     1, 6);

INSERT INTO dbo.Course (Crs_Name, Crs_Duration, Dept_ID)
VALUES
(N'Database Systems',  3, 1),
(N'Programming',        4, 1),
(N'Computer Networks',  3, 4),
(N'Machine Learning',   4, 3),
(N'Systems Analysis',   3, 2),
(N'Cybersecurity Basics', NULL, 4);

INSERT INTO dbo.Topic (Top_Name, Crs_ID)
VALUES
(N'SQL Fundamentals', 1),
(N'Joins and Subqueries', 1),
(N'Programming Basics', 2),
(N'Object Oriented Programming', 2),
(N'Network Models', 3),
(N'IP Addressing', 3),
(N'Supervised Learning', 4),
(N'Unsupervised Learning', 4),
(N'ER Diagrams', 5),
(N'CIA Triad', 6);

INSERT INTO dbo.Stud_Course (St_ID, Crs_ID, Grade)
VALUES
(1,1,95),(1,2,88),(1,3,91),
(2,1,80),(2,2,75),(2,4,84),
(3,1,90),(3,5,93),
(4,2,78),(4,4,89),
(5,3,92),(5,6,87),
(6,1,65),(6,2,72),
(7,1,98),(7,5,86),
(8,3,81),(8,4,94),
(9,6,90),(10,1,NULL);

INSERT INTO dbo.PayRates (Hour_Rate, Overtime)
VALUES (40.00,5),(45.50,4),(39.50,6);

------------------------------------------------------------
-- 3. BASIC SELECT, COLUMN ALIASES AND NULL FILTERING
------------------------------------------------------------

-- Display all students.
SELECT * FROM dbo.Student;

-- Select specific columns and create an alias with a space.
SELECT St_FName + N' ' + St_LName AS [Full Name]
FROM dbo.Student;

-- IS NOT NULL: return courses that have a known duration.
SELECT *
FROM dbo.Course
WHERE Crs_Duration IS NOT NULL;

-- ORDER BY using column positions (1st column, then 2nd column).
SELECT *
FROM dbo.Student
ORDER BY 1, 2;

------------------------------------------------------------
-- 4. INSERT VARIATIONS
------------------------------------------------------------

-- Insert into selected columns.
-- Unspecified nullable / identity / defaulted columns are handled by SQL Server.
INSERT INTO dbo.Student (St_FName, St_LName, St_Age, St_Address, Dept_ID)
VALUES (N'Test', N'Student', 20, NULL, 1);

-- Remove the demonstration row using its known name.
DELETE FROM dbo.Student
WHERE St_FName = N'Test' AND St_LName = N'Student';

-- INSERT based on SELECT: copy matching rows into another table.
IF OBJECT_ID(N'dbo.CairoStudents', N'U') IS NOT NULL DROP TABLE dbo.CairoStudents;
SELECT St_ID, St_FName, St_LName
INTO dbo.CairoStudents
FROM dbo.Student
WHERE St_Address = N'Cairo';

-- SELECT INTO: create a new table and copy rows and selected columns.
IF OBJECT_ID(N'dbo.StudentBackup', N'U') IS NOT NULL DROP TABLE dbo.StudentBackup;
SELECT *
INTO dbo.StudentBackup
FROM dbo.Student;

-- Create a table with the selected columns' structure but no rows.
IF OBJECT_ID(N'dbo.StudentEmptyTemplate', N'U') IS NOT NULL DROP TABLE dbo.StudentEmptyTemplate;
SELECT St_FName, St_Age
INTO dbo.StudentEmptyTemplate
FROM dbo.Student
WHERE 1 = 2;

------------------------------------------------------------
-- 5. UPDATE AND UPDATE WITH JOIN
------------------------------------------------------------

-- Simple UPDATE.
UPDATE dbo.Student
SET St_Address = N'Sohag City'
WHERE St_ID = 1;

-- UPDATE with JOIN: add 5 marks to students enrolled in the
-- course whose topic is named 'Programming Basics'.
UPDATE sc
SET sc.Grade = CASE
                   WHEN sc.Grade + 5 > 100 THEN 100
                   ELSE sc.Grade + 5
               END
FROM dbo.Stud_Course AS sc
WHERE sc.Grade IS NOT NULL
  AND EXISTS
  (
      SELECT 1
      FROM dbo.Topic AS t
      WHERE t.Crs_ID = sc.Crs_ID
        AND t.Top_Name = N'Programming Basics'
  );

-- View the updated grades.
SELECT * FROM dbo.Stud_Course;

------------------------------------------------------------
-- 6. DELETE VS TRUNCATE
------------------------------------------------------------

-- DELETE supports WHERE and removes matching rows.
-- This example uses a dedicated demo table.
IF OBJECT_ID(N'dbo.DeleteDemo', N'U') IS NOT NULL DROP TABLE dbo.DeleteDemo;
CREATE TABLE dbo.DeleteDemo
(
    Demo_ID INT IDENTITY(1,1) PRIMARY KEY,
    Demo_Name NVARCHAR(50)
);

INSERT INTO dbo.DeleteDemo (Demo_Name)
VALUES (N'Ahmed'),(N'Mona'),(N'Omar');

DELETE FROM dbo.DeleteDemo
WHERE Demo_Name = N'Ahmed';

-- TRUNCATE removes ALL rows; no WHERE clause is allowed.
-- It resets IDENTITY to its seed. It cannot be used while another
-- table references this table through a FOREIGN KEY constraint.
IF OBJECT_ID(N'dbo.TruncateDemo', N'U') IS NOT NULL DROP TABLE dbo.TruncateDemo;
CREATE TABLE dbo.TruncateDemo
(
    Demo_ID INT IDENTITY(1,1) PRIMARY KEY,
    Demo_Name NVARCHAR(50)
);

INSERT INTO dbo.TruncateDemo (Demo_Name)
VALUES (N'Row 1'),(N'Row 2'),(N'Row 3');

TRUNCATE TABLE dbo.TruncateDemo;

-- DELETE all rows does not automatically reset IDENTITY.
-- DBCC CHECKIDENT can reseed it; the next generated value depends
-- on the table's current identity state and the reseed value.
DELETE FROM dbo.DeleteDemo;
DBCC CHECKIDENT (N'dbo.DeleteDemo', RESEED, 0);

------------------------------------------------------------
-- 7. NULL FUNCTIONS: ISNULL, COALESCE, NULLIF
------------------------------------------------------------

-- ISNULL: replace NULL with a specified replacement value.
SELECT St_ID, St_FName, ISNULL(St_Age, 20) AS AgeAfterReplacement
FROM dbo.Student;

-- COALESCE: return the first non-NULL expression.
-- Example fallback order: calculated hourly amount, Salary, Bonus, then 0.
SELECT
    Ins_Name,
    COALESCE(Hour_Rate * 40, Salary, Bonus, 0) AS [Total Salary]
FROM dbo.Instructor;

-- NULLIF: return NULL when the two expressions are equal;
-- otherwise return the first expression.
SELECT St_ID, St_Age, Dept_ID,
       NULLIF(St_Age, Dept_ID) AS NullIfResult
FROM dbo.Student
WHERE St_ID = 1;

------------------------------------------------------------
-- 8. OR, IN AND LIKE
------------------------------------------------------------

-- OR.
SELECT St_FName, St_LName
FROM dbo.Student
WHERE St_Age = 20 OR St_Age = 21;

-- IN: match any value in the list.
SELECT St_FName, St_LName
FROM dbo.Student
WHERE St_Age IN (19, 20, 21, 22);

-- LIKE patterns:
-- A%    starts with A
-- _A%   second character is A
-- ___   exactly three characters
-- [A-H]% starts with a letter from A through H
-- [^13579] means a character NOT in the listed set.
SELECT St_FName FROM dbo.Student WHERE St_FName LIKE N'A%';
SELECT St_FName FROM dbo.Student WHERE St_FName LIKE N'_a%';
SELECT St_FName FROM dbo.Student WHERE St_FName LIKE N'___';
SELECT St_FName FROM dbo.Student WHERE St_FName LIKE N'[A-H]%';

-- Contains the text 'oh'.
SELECT * FROM dbo.Student WHERE St_Address LIKE N'%oh%';

-- Starts with A, B or C.
SELECT * FROM dbo.Student WHERE St_FName LIKE N'[ABC]%';

-- Does not start with A, B or C.
SELECT * FROM dbo.Student WHERE St_FName LIKE N'[^ABC]%';

------------------------------------------------------------
-- 9. JOINS
------------------------------------------------------------

-- INNER JOIN: only matching rows from both tables.
SELECT s.St_FName, d.Dept_Name
FROM dbo.Student AS s
INNER JOIN dbo.Department AS d
    ON s.Dept_ID = d.Dept_ID;

-- Equi join using the older comma syntax (same matching condition).
SELECT s.St_FName, d.Dept_Name
FROM dbo.Student AS s, dbo.Department AS d
WHERE s.Dept_ID = d.Dept_ID;

-- Join three tables.
SELECT s.St_FName, d.Dept_Name, i.Ins_Name
FROM dbo.Student AS s
INNER JOIN dbo.Department AS d
    ON s.Dept_ID = d.Dept_ID
INNER JOIN dbo.Instructor AS i
    ON i.Dept_ID = d.Dept_ID
ORDER BY i.Ins_Name;

-- LEFT OUTER JOIN: all rows from the left table, matching rows
-- from the right table; nonmatches on the right become NULL.
SELECT d.Dept_Name, s.St_FName
FROM dbo.Department AS d
LEFT OUTER JOIN dbo.Student AS s
    ON d.Dept_ID = s.Dept_ID;

-- RIGHT OUTER JOIN: all rows from the right table.
SELECT s.St_FName, d.Dept_Name
FROM dbo.Student AS s
RIGHT OUTER JOIN dbo.Department AS d
    ON s.Dept_ID = d.Dept_ID;

-- SELF JOIN: a table joined to itself to show student/supervisor.
SELECT
    student.St_FName AS StudentName,
    supervisor.St_FName AS SupervisorName
FROM dbo.Student AS student
LEFT JOIN dbo.Student AS supervisor
    ON supervisor.St_ID = student.St_Super;

------------------------------------------------------------
-- 10. GROUP BY AND HAVING
------------------------------------------------------------

-- Count students in each department.
SELECT Dept_ID, COUNT(St_ID) AS StudentCount
FROM dbo.Student
GROUP BY Dept_ID;

-- HAVING filters groups after GROUP BY.
SELECT Dept_ID, COUNT(St_ID) AS StudentCount
FROM dbo.Student
GROUP BY Dept_ID
HAVING COUNT(St_ID) > 2;

-- Average grade in each course.
SELECT Crs_ID, AVG(Grade) AS AverageGrade
FROM dbo.Stud_Course
GROUP BY Crs_ID
HAVING COUNT(Grade) >= 2;

------------------------------------------------------------
-- 11. SUBQUERIES
------------------------------------------------------------

-- Students whose age is greater than the average age.
SELECT St_FName, St_LName
FROM dbo.Student
WHERE St_Age > (SELECT AVG(St_Age) FROM dbo.Student);

-- IN with a subquery: instructors who manage a department.
SELECT Ins_Name
FROM dbo.Instructor
WHERE Ins_ID IN
(
    SELECT Dept_Manager
    FROM dbo.Department
    WHERE Dept_Manager IS NOT NULL
);

-- Students enrolled in at least one course from department 4.
SELECT St_FName, St_LName
FROM dbo.Student
WHERE St_ID IN
(
    SELECT sc.St_ID
    FROM dbo.Stud_Course AS sc
    INNER JOIN dbo.Course AS c
        ON c.Crs_ID = sc.Crs_ID
    WHERE c.Dept_ID = 4
);

-- EXISTS: test whether a related row exists. It is not the same as LEFT JOIN;
-- it filters the outer rows based on whether the subquery returns a match.
SELECT s.St_ID, s.St_FName
FROM dbo.Student AS s
WHERE EXISTS
(
    SELECT 1
    FROM dbo.Stud_Course AS sc
    WHERE sc.St_ID = s.St_ID
);

------------------------------------------------------------
-- 12. TOP AND TOP WITH TIES
------------------------------------------------------------

-- TOP 5 rows according to grade.
SELECT TOP (5) St_ID, Crs_ID, Grade
FROM dbo.Stud_Course
WHERE Grade IS NOT NULL
ORDER BY Grade DESC;

-- WITH TIES includes extra rows tied at the last selected value.
-- ORDER BY is required when using WITH TIES.
SELECT TOP (5) WITH TIES St_ID, Crs_ID, Grade
FROM dbo.Stud_Course
WHERE Grade IS NOT NULL
ORDER BY Grade DESC;

-- Random sample of 5 students.
SELECT TOP (5) *
FROM dbo.Student
ORDER BY NEWID();

------------------------------------------------------------
-- 13. SET OPERATORS
------------------------------------------------------------

-- UNION combines result sets and removes duplicate rows.
SELECT St_FName AS PersonName FROM dbo.Student
UNION
SELECT Ins_Name FROM dbo.Instructor;

-- UNION ALL combines result sets and keeps duplicates.
SELECT St_FName AS PersonName FROM dbo.Student
UNION ALL
SELECT Ins_Name FROM dbo.Instructor;

-- INTERSECT returns rows common to both result sets.
SELECT St_ID FROM dbo.Student
INTERSECT
SELECT St_ID FROM dbo.Stud_Course;

-- EXCEPT returns rows in the first result that are not in the second.
-- Students who are not enrolled in any course.
SELECT St_ID FROM dbo.Student
EXCEPT
SELECT St_ID FROM dbo.Stud_Course;

------------------------------------------------------------
-- 14. EXTRA PROJECT QUERIES (REALISTIC REPORTS)
------------------------------------------------------------

-- Student transcript: student, course and grade.
SELECT
    s.St_ID,
    s.St_FName + N' ' + s.St_LName AS StudentName,
    c.Crs_Name,
    sc.Grade
FROM dbo.Student AS s
INNER JOIN dbo.Stud_Course AS sc ON sc.St_ID = s.St_ID
INNER JOIN dbo.Course AS c ON c.Crs_ID = sc.Crs_ID
ORDER BY s.St_ID, c.Crs_Name;

-- Department report: department, manager and student count.
SELECT
    d.Dept_Name,
    i.Ins_Name AS ManagerName,
    COUNT(s.St_ID) AS StudentCount
FROM dbo.Department AS d
LEFT JOIN dbo.Instructor AS i ON i.Ins_ID = d.Dept_Manager
LEFT JOIN dbo.Student AS s ON s.Dept_ID = d.Dept_ID
GROUP BY d.Dept_ID, d.Dept_Name, i.Ins_Name
ORDER BY StudentCount DESC;

-- Course performance report.
SELECT
    c.Crs_Name,
    COUNT(sc.St_ID) AS EnrolledStudents,
    AVG(sc.Grade) AS AverageGrade,
    MAX(sc.Grade) AS HighestGrade,
    MIN(sc.Grade) AS LowestGrade
FROM dbo.Course AS c
LEFT JOIN dbo.Stud_Course AS sc ON sc.Crs_ID = c.Crs_ID
GROUP BY c.Crs_ID, c.Crs_Name
ORDER BY c.Crs_Name;

------------------------------------------------------------
-- 15. ADVANCED DATABASE OBJECTS
------------------------------------------------------------

-- 15.1 Audit table: keeps a history of grade changes.
IF OBJECT_ID(N'dbo.GradeAudit', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.GradeAudit
    (
        Audit_ID   BIGINT IDENTITY(1,1) CONSTRAINT PK_GradeAudit PRIMARY KEY,
        St_ID      INT NOT NULL,
        Crs_ID     INT NOT NULL,
        Old_Grade  DECIMAL(5,2) NULL,
        New_Grade  DECIMAL(5,2) NULL,
        Changed_At DATETIME2(0) NOT NULL CONSTRAINT DF_GradeAudit_ChangedAt DEFAULT SYSUTCDATETIME(),
        Changed_By SYSNAME NOT NULL CONSTRAINT DF_GradeAudit_ChangedBy DEFAULT SUSER_SNAME()
    );
END;
GO

-- 15.2 Views: reusable saved SELECT statements.
CREATE OR ALTER VIEW dbo.vw_StudentTranscript
AS
    SELECT
        s.St_ID,
        CONCAT(s.St_FName, N' ', s.St_LName) AS StudentName,
        c.Crs_ID,
        c.Crs_Name,
        sc.Grade
    FROM dbo.Student AS s
    INNER JOIN dbo.Stud_Course AS sc ON sc.St_ID = s.St_ID
    INNER JOIN dbo.Course AS c ON c.Crs_ID = sc.Crs_ID;
GO

CREATE OR ALTER VIEW dbo.vw_DepartmentSummary
AS
    SELECT
        d.Dept_ID,
        d.Dept_Name,
        i.Ins_Name AS ManagerName,
        COUNT(s.St_ID) AS StudentCount
    FROM dbo.Department AS d
    LEFT JOIN dbo.Instructor AS i ON i.Ins_ID = d.Dept_Manager
    LEFT JOIN dbo.Student AS s ON s.Dept_ID = d.Dept_ID
    GROUP BY d.Dept_ID, d.Dept_Name, i.Ins_Name;
GO

CREATE OR ALTER VIEW dbo.vw_CoursePerformance
AS
    SELECT
        c.Crs_ID,
        c.Crs_Name,
        COUNT(sc.St_ID) AS EnrollmentCount,
        AVG(sc.Grade) AS AverageGrade,
        MAX(sc.Grade) AS HighestGrade,
        MIN(sc.Grade) AS LowestGrade
    FROM dbo.Course AS c
    LEFT JOIN dbo.Stud_Course AS sc ON sc.Crs_ID = c.Crs_ID
    GROUP BY c.Crs_ID, c.Crs_Name;
GO

-- 15.3 Stored procedure: enroll a student in a course safely.
CREATE OR ALTER PROCEDURE dbo.usp_EnrollStudent
    @StudentID INT,
    @CourseID  INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS (SELECT 1 FROM dbo.Student WHERE St_ID = @StudentID)
            THROW 50001, 'Student ID does not exist.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.Course WHERE Crs_ID = @CourseID)
            THROW 50002, 'Course ID does not exist.', 1;

        IF EXISTS
        (
            SELECT 1
            FROM dbo.Stud_Course
            WHERE St_ID = @StudentID AND Crs_ID = @CourseID
        )
            THROW 50003, 'Student is already enrolled in this course.', 1;

        INSERT INTO dbo.Stud_Course (St_ID, Crs_ID, Grade)
        VALUES (@StudentID, @CourseID, NULL);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

-- 15.4 Stored procedure: update a student's course grade.
CREATE OR ALTER PROCEDURE dbo.usp_UpdateStudentGrade
    @StudentID INT,
    @CourseID  INT,
    @NewGrade  DECIMAL(5,2)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF @NewGrade IS NULL OR @NewGrade < 0 OR @NewGrade > 100
            THROW 50004, 'Grade must be between 0 and 100.', 1;

        IF NOT EXISTS
        (
            SELECT 1
            FROM dbo.Stud_Course
            WHERE St_ID = @StudentID AND Crs_ID = @CourseID
        )
            THROW 50005, 'Enrollment record was not found.', 1;

        UPDATE dbo.Stud_Course
        SET Grade = @NewGrade
        WHERE St_ID = @StudentID AND Crs_ID = @CourseID;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

-- 15.5 Trigger: record grade changes in GradeAudit.
-- Handles multi-row UPDATE statements.
CREATE OR ALTER TRIGGER dbo.trg_Stud_Course_GradeAudit
ON dbo.Stud_Course
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.GradeAudit (St_ID, Crs_ID, Old_Grade, New_Grade)
    SELECT
        i.St_ID,
        i.Crs_ID,
        d.Grade,
        i.Grade
    FROM inserted AS i
    INNER JOIN deleted AS d
        ON d.St_ID = i.St_ID
       AND d.Crs_ID = i.Crs_ID
    WHERE i.Grade <> d.Grade
       OR (i.Grade IS NULL AND d.Grade IS NOT NULL)
       OR (i.Grade IS NOT NULL AND d.Grade IS NULL);
END;
GO

-- 15.6 Demonstrate the views (safe read-only examples).
SELECT * FROM dbo.vw_StudentTranscript ORDER BY St_ID, Crs_Name;
SELECT * FROM dbo.vw_DepartmentSummary ORDER BY StudentCount DESC;
SELECT * FROM dbo.vw_CoursePerformance ORDER BY Crs_Name;

-- Example procedure calls (commented to avoid changing data automatically):
-- EXEC dbo.usp_EnrollStudent @StudentID = 10, @CourseID = 5;
-- EXEC dbo.usp_UpdateStudentGrade @StudentID = 10, @CourseID = 1, @NewGrade = 85;
-- SELECT * FROM dbo.GradeAudit ORDER BY Audit_ID DESC;

------------------------------------------------------------
-- 16. FINAL CHECKS
------------------------------------------------------------
SELECT N'Department' AS TableName, COUNT(*) AS RecordCount FROM dbo.Department
UNION ALL
SELECT N'Student', COUNT(*) FROM dbo.Student
UNION ALL
SELECT N'Instructor', COUNT(*) FROM dbo.Instructor
UNION ALL
SELECT N'Course', COUNT(*) FROM dbo.Course
UNION ALL
SELECT N'Topic', COUNT(*) FROM dbo.Topic
UNION ALL
SELECT N'Stud_Course', COUNT(*) FROM dbo.Stud_Course
UNION ALL
SELECT N'PayRates', COUNT(*) FROM dbo.PayRates;
GO

/*
============================================================
 END OF PROJECT SCRIPT
============================================================
*/
