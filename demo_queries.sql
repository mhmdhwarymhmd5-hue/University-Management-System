/*
============================================================
 DEMO QUERIES
============================================================
 How to use:
   1) Run the main project script first (University_Management_System_SQL_Server.sql).
   2) Open this file in a NEW query window in SSMS.
   3) For each block below: select ONLY that block with the mouse,
      press F5, then take the screenshot (Win + Shift + S).
============================================================
*/

USE UniversityManagementDB;
GO

------------------------------------------------------------
-- SCREENSHOT 1: views.png
-- Select the line below and press F5
------------------------------------------------------------
SELECT * FROM dbo.vw_DepartmentSummary ORDER BY StudentCount DESC;


------------------------------------------------------------
-- SCREENSHOT 2: grade-audit.png  (the trigger in action)
-- Select ALL lines from BEGIN TRANSACTION to ROLLBACK and press F5.
-- ROLLBACK at the end puts the data back as it was.
------------------------------------------------------------
BEGIN TRANSACTION;

EXEC dbo.usp_UpdateStudentGrade @StudentID = 1, @CourseID = 1, @NewGrade = 77;
SELECT * FROM dbo.GradeAudit;

ROLLBACK TRANSACTION;


------------------------------------------------------------
-- SCREENSHOT 3: final-checks.png  (row count of every table)
-- Select all the lines below and press F5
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
SELECT N'PayRates', COUNT(*) FROM dbo.PayRates
UNION ALL
SELECT N'GradeAudit', COUNT(*) FROM dbo.GradeAudit;
