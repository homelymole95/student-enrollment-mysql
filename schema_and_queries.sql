-- ============================================================
-- Student Course Enrollment Management System
-- MySQL Database Design & Query Implementation
-- ============================================================

SELECT VERSION() AS mysql_version;
SHOW DATABASES;

CREATE DATABASE IF NOT EXISTS sms_lab
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;
USE sms_lab;

-- ============================================================
-- 1. DDL: Schema Definition
-- ============================================================

-- Clean up existing objects
DROP VIEW IF EXISTS v_course_credit_ok, v_cs_student;
DROP TRIGGER IF EXISTS trg_enroll_after_insert;
DROP TABLE IF EXISTS enroll_audit;
DROP TABLE IF EXISTS scratch_drop_demo;
DROP TABLE IF EXISTS enrollment;
DROP TABLE IF EXISTS course;
DROP TABLE IF EXISTS student;
DROP TABLE IF EXISTS teacher;
DROP TABLE IF EXISTS department;

CREATE TABLE department (
    did   INT PRIMARY KEY,
    dname VARCHAR(40) NOT NULL UNIQUE
);

CREATE TABLE teacher (
    tid   INT PRIMARY KEY,
    tname VARCHAR(30) NOT NULL,
    did   INT NOT NULL,
    CONSTRAINT fk_teacher_dept
      FOREIGN KEY (did) REFERENCES department(did)
);

CREATE TABLE student (
    sid         INT PRIMARY KEY,
    sname       VARCHAR(30) NOT NULL,
    gender      CHAR(1) NOT NULL CHECK (gender IN ('M', 'F')),
    did         INT NOT NULL,
    enroll_year INT NOT NULL CHECK (enroll_year BETWEEN 2000 AND 2030),
    email       VARCHAR(80) UNIQUE,
    CONSTRAINT fk_student_dept
      FOREIGN KEY (did) REFERENCES department(did)
);

CREATE TABLE course (
    cid    INT PRIMARY KEY,
    cname  VARCHAR(60) NOT NULL,
    credit DECIMAL(3,1) NOT NULL CHECK (credit > 0),
    tid    INT NOT NULL,
    CONSTRAINT fk_course_teacher
      FOREIGN KEY (tid) REFERENCES teacher(tid)
);

CREATE TABLE enrollment (
    sid      INT NOT NULL,
    cid      INT NOT NULL,
    semester VARCHAR(20) NOT NULL,
    grade    DECIMAL(5,2) CHECK (grade IS NULL OR (grade >= 0 AND grade <= 100)),
    PRIMARY KEY (sid, cid, semester),
    CONSTRAINT fk_enroll_student
      FOREIGN KEY (sid) REFERENCES student(sid),
    CONSTRAINT fk_enroll_course
      FOREIGN KEY (cid) REFERENCES course(cid)
);

-- Schema modifications
ALTER TABLE student ADD COLUMN phone VARCHAR(20) NULL AFTER email;
ALTER TABLE course MODIFY cname VARCHAR(80) NOT NULL;

-- ============================================================
-- 2. DML: Data Population
-- ============================================================

INSERT INTO department (did, dname) VALUES
(10, '睿信书院'),
(20, '特立书院'),
(30, '北京书院');

INSERT INTO teacher (tid, tname, did) VALUES
(1, '张维舟', 10),
(2, '李澄岚', 20),
(3, '王承砚', 10);

INSERT INTO student (sid, sname, gender, did, enroll_year, email, phone) VALUES
(1001, '陈知行', 'M', 10, 2022, 'chenzhixing@bit.edu', '13800000001'),
(1002, '林若棠', 'F', 10, 2021, 'linruotang@bit.edu',  '13800000002'),
(1003, '高景澄', 'M', 20, 2022, 'gaojingcheng@bit.edu', NULL),
(1004, '赵晚晴', 'F', 30, 2023, 'zhaowanqing@bit.edu', NULL);

INSERT INTO course (cid, cname, credit, tid) VALUES
(2001, '数据库原理', 3.0, 1),
(2002, '矩阵分析',   4.0, 2),
(2003, '机器学习',   3.5, 1);

INSERT INTO enrollment (sid, cid, semester, grade) VALUES
(1001, 2001, '2025-Fall', 88.5),
(1002, 2001, '2025-Fall', 79.0),
(1003, 2002, '2025-Fall', 91.0),
(1004, 2003, '2025-Fall', 76.0);

-- ============================================================
-- 3. DML: INSERT / UPDATE / DELETE Operations
-- ============================================================

-- 3.1 INSERT examples
INSERT INTO teacher (tid, tname, did) VALUES (4, '周庭川', 30);

INSERT INTO student (sid, sname, gender, did, enroll_year, email)
VALUES (1005, '孙映荷', 'F', 10, 2024, 'sunyinghe@bit.edu');

INSERT INTO enrollment (sid, cid, semester, grade)
SELECT sid, 2001, '2026-Spring', 72.0
FROM student
WHERE sid = 1005;

-- 3.2 DELETE with subquery
DELETE FROM enrollment
WHERE sid = 1005 AND cid = 2001 AND semester = '2026-Spring';

INSERT INTO enrollment (sid, cid, semester, grade)
SELECT sid, 2001, '2026-Spring', 68.0
FROM student
WHERE sid = 1005;

DELETE FROM enrollment
WHERE sid IN (
    SELECT sid FROM student WHERE sname = '孙映荷'
);

DELETE FROM student WHERE sid = 1005;
DELETE FROM teacher WHERE tid = 4;

-- 3.3 UPDATE with subquery
UPDATE enrollment
SET grade = 90.0
WHERE sid = 1001 AND cid = 2001 AND semester = '2025-Fall';

UPDATE student s
SET s.did = (
    SELECT d.did FROM department d WHERE d.dname = '特立书院' LIMIT 1
)
WHERE s.sid = 1004;

UPDATE student s
SET s.did = (
    SELECT d.did FROM department d WHERE d.dname = '北京书院' LIMIT 1
)
WHERE s.sid = 1004;

-- 3.4 DROP TABLE demo
CREATE TABLE scratch_drop_demo (
    id   INT PRIMARY KEY,
    note VARCHAR(40) NOT NULL
);
INSERT INTO scratch_drop_demo VALUES (1, '用于演示 DROP TABLE');
DROP TABLE scratch_drop_demo;

-- ============================================================
-- 4. Queries: Basic SELECT & Aggregation
-- ============================================================

-- Row count per table
SELECT 'department' AS tbl, COUNT(*) AS n FROM department
UNION ALL SELECT 'teacher', COUNT(*) FROM teacher
UNION ALL SELECT 'student', COUNT(*) FROM student
UNION ALL SELECT 'course', COUNT(*) FROM course
UNION ALL SELECT 'enrollment', COUNT(*) FROM enrollment;

-- Filtered selection
SELECT sid, sname, enroll_year
FROM student
WHERE did = 10;

-- Aggregation with GROUP BY
SELECT cid, AVG(grade) AS avg_grade, COUNT(*) AS cnt
FROM enrollment
GROUP BY cid;

-- Aggregation with HAVING
SELECT cid, AVG(grade) AS avg_grade
FROM enrollment
GROUP BY cid
HAVING AVG(grade) >= 80;

-- ============================================================
-- 5. Queries: JOINs & Subqueries
-- ============================================================

-- 5.1 Self-join
SELECT s1.sname AS a_name, s2.sname AS b_name, s1.did AS dept_id
FROM student s1
JOIN student s2
  ON s1.did = s2.did AND s1.sid < s2.sid;

-- 5.2 Multi-table JOIN (4 tables)
SELECT s.sname, d.dname, c.cname, e.semester, e.grade
FROM enrollment e
JOIN student s    ON s.sid = e.sid
JOIN course c    ON c.cid = e.cid
JOIN department d ON d.did = s.did;

-- 5.3 Subquery with IN
SELECT DISTINCT s.sname
FROM student s
WHERE s.sid IN (
    SELECT e.sid
    FROM enrollment e
    WHERE e.grade > (SELECT AVG(grade) FROM enrollment)
);

-- 5.4 Correlated subquery
SELECT e1.*
FROM enrollment e1
WHERE e1.grade = (
    SELECT MAX(e2.grade)
    FROM enrollment e2
    WHERE e2.cid = e1.cid
);

-- 5.5 EXISTS / NOT EXISTS
SELECT s.*
FROM student s
WHERE EXISTS (
    SELECT 1
    FROM enrollment e
    WHERE e.sid = s.sid AND e.cid = 2001
);

SELECT s.sname
FROM student s
WHERE NOT EXISTS (
    SELECT 1
    FROM enrollment e
    WHERE e.sid = s.sid AND e.cid = 2003
);

-- 5.6 ANY / ALL
SELECT cname, credit
FROM course
WHERE credit > ANY (
    SELECT credit FROM course WHERE tid = 1
);

SELECT cname, credit
FROM course
WHERE credit >= ALL (
    SELECT credit FROM course WHERE tid = 1
);

-- 5.7 UNION
SELECT sid FROM student WHERE did = 10
UNION
SELECT sid FROM enrollment WHERE cid = 2001;

-- ============================================================
-- 6. Views
-- ============================================================

CREATE VIEW v_cs_student AS
SELECT sid, sname, email, phone
FROM student
WHERE did = 10;

SELECT * FROM v_cs_student;

-- Updatable view
UPDATE v_cs_student
SET email = 'chenzhixing_new@bit.edu'
WHERE sid = 1001;

UPDATE student SET email = 'chenzhixing@bit.edu' WHERE sid = 1001;

-- View with WITH CHECK OPTION
CREATE VIEW v_course_credit_ok AS
SELECT cid, cname, credit, tid
FROM course
WHERE credit >= 3.0
WITH LOCAL CHECK OPTION;

SELECT * FROM v_course_credit_ok;

DROP VIEW IF EXISTS v_cs_student;
DROP VIEW IF EXISTS v_course_credit_ok;

-- ============================================================
-- 7. Constraints & Triggers
-- ============================================================

-- Add / drop CHECK constraint
ALTER TABLE student
  ADD CONSTRAINT chk_sid_positive CHECK (sid > 0);

ALTER TABLE student
  DROP CHECK chk_sid_positive;

-- Trigger for enrollment auditing
CREATE TABLE enroll_audit (
    aid         INT AUTO_INCREMENT PRIMARY KEY,
    sid         INT NOT NULL,
    cid         INT NOT NULL,
    semester    VARCHAR(20) NOT NULL,
    action_time DATETIME NOT NULL
);

CREATE TRIGGER trg_enroll_after_insert
AFTER INSERT ON enrollment
FOR EACH ROW
INSERT INTO enroll_audit (sid, cid, semester, action_time)
VALUES (NEW.sid, NEW.cid, NEW.semester, NOW());

INSERT INTO enrollment (sid, cid, semester, grade)
VALUES (1003, 2003, '2026-Spring', 82.0);

SELECT * FROM enroll_audit ORDER BY aid DESC LIMIT 5;

DROP TRIGGER IF EXISTS trg_enroll_after_insert;
DROP TABLE IF EXISTS enroll_audit;

-- ============================================================
-- 8. User & Privilege Management
-- ============================================================

CREATE USER IF NOT EXISTS 'lab_ro'@'localhost' IDENTIFIED BY 'readonly_pass';
CREATE USER IF NOT EXISTS 'lab_rw'@'localhost' IDENTIFIED BY 'readwrite_pass';
CREATE ROLE IF NOT EXISTS 'role_lab_select';
GRANT SELECT ON sms_lab.* TO role_lab_select;
GRANT role_lab_select TO 'lab_ro'@'localhost';
SET DEFAULT ROLE role_lab_select TO 'lab_ro'@'localhost';

GRANT SELECT, UPDATE ON sms_lab.student TO 'lab_rw'@'localhost';

FLUSH PRIVILEGES;

REVOKE SELECT, UPDATE ON sms_lab.student FROM 'lab_rw'@'localhost';
REVOKE role_lab_select FROM 'lab_ro'@'localhost';
DROP ROLE IF EXISTS role_lab_select;
DROP USER IF EXISTS 'lab_ro'@'localhost';
DROP USER IF EXISTS 'lab_rw'@'localhost';

FLUSH PRIVILEGES;

-- ============================================================
-- 9. Verification: SQL Behavior Edge Cases
-- ============================================================

-- 9.1 GROUP BY: SELECT column rules
SELECT @@sql_mode;

SELECT cid, sid, AVG(grade) AS avg_grade
FROM enrollment
GROUP BY cid;

SELECT cid, AVG(grade) AS avg_grade
FROM enrollment
GROUP BY cid;

-- 9.2 Views: partial / omitted column naming
DROP VIEW IF EXISTS v_verify_partial_ok, v_verify_partial_bad;
DROP VIEW IF EXISTS v_verify_omit_ok, v_verify_omit_bad;

CREATE VIEW v_verify_partial_ok(col_sid, col_name) AS
SELECT sid, sname FROM student;
SELECT * FROM v_verify_partial_ok LIMIT 3;

CREATE VIEW v_verify_omit_ok AS
SELECT sid, sname FROM student;
SELECT * FROM v_verify_omit_ok LIMIT 3;

DROP VIEW IF EXISTS v_verify_partial_ok, v_verify_omit_ok;

-- 9.3 Views: WITH CHECK OPTION behavior
DROP VIEW IF EXISTS v_verify_check_course;

CREATE VIEW v_verify_check_course AS
SELECT cid, cname, credit, tid
FROM course
WHERE credit >= 3.0
WITH LOCAL CHECK OPTION;

SELECT * FROM v_verify_check_course;

UPDATE v_verify_check_course
SET credit = 2.0
WHERE cid = 2001;

DROP VIEW IF EXISTS v_verify_check_course;

-- 9.4 View updatability
DROP VIEW IF EXISTS v_verify_update_ok, v_verify_update_bad;

CREATE VIEW v_verify_update_ok AS
SELECT sid, sname, email
FROM student
WHERE did = 10;

UPDATE v_verify_update_ok
SET email = 'chenzhixing_verify@bit.edu'
WHERE sid = 1001;

SELECT sid, sname, email FROM student WHERE sid = 1001;
UPDATE student SET email = 'chenzhixing@bit.edu' WHERE sid = 1001;

CREATE VIEW v_verify_update_bad AS
SELECT cid, AVG(grade) AS avg_grade
FROM enrollment
GROUP BY cid;

SELECT * FROM v_verify_update_bad;

DROP VIEW IF EXISTS v_verify_update_ok, v_verify_update_bad;

-- 9.5 Dropping base table: impact on views
DROP VIEW IF EXISTS v_verify_drop_base;
DROP TABLE IF EXISTS verify_drop_base;

CREATE TABLE verify_drop_base (
    id   INT PRIMARY KEY,
    note VARCHAR(30) NOT NULL
);
INSERT INTO verify_drop_base VALUES (1, 'drop base test');

CREATE VIEW v_verify_drop_base AS
SELECT id, note FROM verify_drop_base;

SELECT * FROM v_verify_drop_base;
DROP TABLE verify_drop_base;

DROP VIEW IF EXISTS v_verify_drop_base;

-- 9.6 Privilege management
SHOW GRANTS FOR CURRENT_USER();

-- 9.7 Integrity constraint enforcement
-- The following INSERT statements are expected to fail — they verify that
-- MySQL correctly enforces primary key, foreign key, CHECK, and domain constraints.

-- Expected to fail: duplicate primary key (sid = 1001 already exists)
INSERT INTO student (sid, sname, gender, did, enroll_year, email, phone)
VALUES (1001, '重复学号', 'M', 10, 2024, 'dup_sid@bit.edu', NULL);

-- Expected to fail: foreign key violation (did = 999 does not exist in department)
INSERT INTO student (sid, sname, gender, did, enroll_year, email, phone)
VALUES (1999, '无效书院', 'F', 999, 2024, 'bad_dept@bit.edu', NULL);

-- Expected to fail: CHECK constraint violation (gender must be 'M' or 'F')
INSERT INTO student (sid, sname, gender, did, enroll_year, email, phone)
VALUES (1998, '性别非法', 'X', 10, 2024, 'bad_gender@bit.edu', NULL);

-- Expected to fail: CHECK constraint violation (grade must be between 0 and 100)
INSERT INTO enrollment (sid, cid, semester, grade)
VALUES (1001, 2002, '2026-Fall', 120.0);

-- 9.8 UNION vs UNION ALL
SELECT sid FROM student WHERE did = 10
UNION
SELECT sid FROM enrollment WHERE cid = 2001;

SELECT sid FROM student WHERE did = 10
UNION ALL
SELECT sid FROM enrollment WHERE cid = 2001;
