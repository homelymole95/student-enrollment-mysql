# Student Course Enrollment Management System — MySQL Database Design

A relational database project for managing student course enrollment, built as part of the **Database Principles** coursework at Central University of Finance and Economics (CUFE), joint program with Beijing Institute of Technology (BIT).

The project covers the full database development lifecycle: schema design, data manipulation, query optimization, view management, trigger automation, privilege control, and integrity constraint enforcement — along with experimental verification of SQL edge-case behaviors.

## Tech Stack

- **Database**: MySQL 8.0
- **Language**: SQL (DDL, DML, DCL)
- **Concepts**: ER modeling, normalization, views, triggers, user/role privilege management

## Schema Design

```
department (did, dname)
teacher    (tid, tname, did → department)
student    (sid, sname, gender, did → department, enroll_year, email, phone)
course     (cid, cname, credit, tid → teacher)
enrollment (sid → student, cid → course, semester, grade)
```

- 5 core tables with **primary keys**, **foreign keys**, **UNIQUE**, and **CHECK** constraints
- Schema modifications: `ALTER TABLE` (add columns, modify column types, add/drop constraints)

## What's Covered

### Data Definition (DDL)
- `CREATE TABLE` with integrity constraints (PK, FK, UNIQUE, CHECK)
- `ALTER TABLE` — add/modify columns, add/drop constraints
- `DROP TABLE` — cascade behavior verification

### Data Queries (DQL)
- **Single-table** queries with filtering (`WHERE`)
- **Aggregation**: `GROUP BY` + `HAVING`, with `AVG` / `COUNT` / `MAX`
- **JOINs**: self-join, 4-table JOIN spanning student / course / department / enrollment
- **Subqueries**: uncorrelated (`IN`, `ANY`, `ALL`), correlated subqueries, `EXISTS` / `NOT EXISTS`
- **Set operations**: `UNION` vs `UNION ALL` (with experimental verification)

### Data Manipulation (DML)
- `INSERT`: complete row, partial row, subquery-based insert
- `DELETE`: direct delete, subquery-based delete
- `UPDATE`: direct update, subquery-based update

### Views
- Creating views for filtered data access
- Updatable vs non-updatable views
- `WITH LOCAL CHECK OPTION` — enforcing view constraints on updates
- Experimental verification: partial column naming, view-drop behavior on base table deletion

### Triggers
- `AFTER INSERT` trigger for automated enrollment auditing
- Trigger activation and cleanup (`DROP TRIGGER`)

### Privilege Management
- `CREATE USER` and `CREATE ROLE`
- `GRANT` / `REVOKE` at table and database level
- Role-based access control with `SET DEFAULT ROLE`
- Verification of permission enforcement

### Integrity Constraints
- Domain constraints (`CHECK`), entity integrity (`PRIMARY KEY`), referential integrity (`FOREIGN KEY`)
- Adding and dropping constraints post table creation
- Experimental validation: duplicate PK rejection, invalid FK rejection, CHECK violation rejection

## Experimental Verification

The following SQL edge cases were tested and documented in the scripts:

| # | Question | Verified Behavior |
|---|----------|-------------------|
| 1 | Can non-`GROUP BY` columns appear in `SELECT`? | Tested with `sql_mode` inspection |
| 2 | Can view column names be partially specified or fully omitted? | Both cases tested; omission fails on duplicate column names |
| 3 | Can a view update violate its own `WHERE` clause? | Tested with `WITH LOCAL CHECK OPTION` |
| 4 | Are all views updatable? | Aggregation-based views confirmed non-updatable |
| 5 | Does dropping a base table cascade to its views? | Tested — view persists but becomes invalid |
| 6 | `WITH GRANT OPTION` vs `WITH ADMIN OPTION` | Inspected via `SHOW GRANTS` |
| 7 | Does the DBMS enforce integrity constraints? | Duplicate PK, invalid FK, invalid CHECK values all rejected |
| 8 | `UNION` vs `UNION ALL` | Verified deduplication behavior of `UNION` |

## Files

| File | Description |
|------|-------------|
| `schema_and_queries.sql` | Complete aggregated script: DDL, DML, queries, views, triggers, privilege management, and verification tests |

---

*Course project — Database Principles, 2025 Fall Semester.*
