## 1. Project Title and One-Line Description
**PLSQL practise** — A learning project with Oracle PL/SQL scripts for queries, functions, procedures, cursors, and triggers.

## 2. Why I Built This
I built this as a hands-on PL/SQL practice project. The goal was to work through common Oracle database tasks using realistic employee, department, and project data. It was used to learn how PL/SQL logic fits around normal SQL.

## 3. Tech Stack
- **Oracle PL/SQL** — Used for stored procedures, functions, triggers, and procedural logic.
- **Oracle SQL** — Used for table creation, joins, aggregates, and test queries.

## 4. Features
- SQL queries for employee, department, and project data.
- Stored procedures for printing profiles and department-based employee lists.
- Salary update procedure with history logging.
- Triggers for salary auditing and salary validation.
- Scalar functions and table-returning functions.
- Cursor examples: implicit, explicit, parameterized, and REF CURSOR.

## 5. What I Learned
- Built PL/SQL procedures with `DBMS_OUTPUT`, `LISTAGG`, and exception handling.
- Used row-level triggers with `:OLD` and `:NEW` values for audit logging.
- Wrote scalar functions for age, tenure, and cross-table lookups.
- Implemented cursor-based control flow for record-by-record processing.
- Worked with relational joins and aggregates across employee, project, and department tables.

## 6. How to Run It
**Prerequisites**
- Oracle Database
- SQL*Plus or Oracle SQL Developer
- Permission to create tables, types, procedures, and triggers

**How to clone**
```bash
git clone <repo-url>
cd plsql-practise
```

**How to configure**
1. Open `ddl.sql` and run it first.
2. Then run `practise.sql`, `practise_functions.sql`, and `practise_cursors.sql`.
3. Enable output when needed:
```sql
SET SERVEROUTPUT ON;
```

**How to run**
- Execute the scripts in SQL Developer or SQL*Plus.
- Run procedure calls and test queries from the same session.

**Where to access it**
- No web UI.
- Results appear in the SQL client output panel.

## 7. Known Limitations
- This is a script-based learning project, not an application.
- Some procedures depend on `DBMS_OUTPUT`, so results are manual.
- A few files contain repeated or alternative versions of the same trigger or procedure.
- The scripts assume the schema already exists and the sample data loads successfully.