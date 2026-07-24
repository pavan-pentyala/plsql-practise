-- 1. DEPARTMENT
CREATE TABLE department (
    department_id   NUMBER PRIMARY KEY,
    department_name VARCHAR2(50) NOT NULL,
    location        VARCHAR2(50)
);

-- 2. EMPLOYEES
CREATE TABLE employees (
    employee_id       NUMBER PRIMARY KEY,
    first_name        VARCHAR2(50) NOT NULL,
    last_name         VARCHAR2(50) NOT NULL,
    date_of_birth     DATE,
    gender            VARCHAR2(10),
    date_of_joining   DATE,
    employment_status VARCHAR2(10) CHECK (employment_status IN ('ACTIVE','INACTIVE','RESIGNED')),
    salary            NUMBER(10,2)
);

-- 3. EMPLOYEE_DEPARTMENT (Junction)
CREATE TABLE employee_department (
    emp_dept_id     NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    employee_id     NUMBER REFERENCES employees(employee_id),
    department_id   NUMBER REFERENCES department(department_id),
    start_date      DATE,
    end_date        DATE
);

-- 4. PROJECTS
CREATE TABLE projects (
    project_id      NUMBER PRIMARY KEY,
    project_name    VARCHAR2(100) NOT NULL,
    department_id   NUMBER REFERENCES department(department_id),
    start_date      DATE,
    end_date        DATE,
    budget          NUMBER(12,2)
);

-- 5. EMPLOYEE_PROJECT (Junction)
CREATE TABLE employee_project (
    emp_project_id  NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    employee_id     NUMBER REFERENCES employees(employee_id),
    project_id      NUMBER REFERENCES projects(project_id),
    role            VARCHAR2(50),
    hours_allocated NUMBER
);

-- 6. SALARY_HISTORY
CREATE TABLE salary_history (
    history_id      NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    employee_id     NUMBER REFERENCES employees(employee_id),
    old_salary      NUMBER(10,2),
    new_salary      NUMBER(10,2),
    changed_at      TIMESTAMP DEFAULT SYSTIMESTAMP
);

CREATE TABLE department_budget_summary (
    department_id NUMBER PRIMARY KEY REFERENCES department(department_id),
    total_allocated_budget NUMBER(15,2) DEFAULT 0,
    last_updated TIMESTAMP DEFAULT SYSTIMESTAMP
);

-- DEPARTMENTS
INSERT INTO department VALUES (1, 'Engineering',  'Chennai');
INSERT INTO department VALUES (2, 'HR',            'Bangalore');
INSERT INTO department VALUES (3, 'Finance',       'Mumbai');
INSERT INTO department VALUES (4, 'Marketing',     'Delhi');
INSERT INTO department VALUES (5, 'Operations',    'Hyderabad');

-- EMPLOYEES
INSERT INTO employees VALUES (101, 'Alice',   'Smith',   DATE '1995-03-10', 'F', DATE '2018-06-01', 'ACTIVE',   75000);
INSERT INTO employees VALUES (102, 'Bob',     'Jones',   DATE '1990-07-22', 'M', DATE '2015-03-15', 'ACTIVE',   90000);
INSERT INTO employees VALUES (103, 'Carol',   'White',   DATE '1992-11-05', 'F', DATE '2017-09-20', 'ACTIVE',   65000);
INSERT INTO employees VALUES (104, 'David',   'Brown',   DATE '1988-01-30', 'M', DATE '2012-01-10', 'INACTIVE', 80000);
INSERT INTO employees VALUES (105, 'Eva',     'Green',   DATE '1997-05-18', 'F', DATE '2020-07-01', 'ACTIVE',   55000);
INSERT INTO employees VALUES (106, 'Frank',   'Black',   DATE '1985-09-25', 'M', DATE '2010-11-05', 'RESIGNED', 95000);
INSERT INTO employees VALUES (107, 'Grace',   'Lee',     DATE '1993-04-14', 'F', DATE '2019-02-28', 'ACTIVE',   70000);
INSERT INTO employees VALUES (108, 'Henry',   'Wilson',  DATE '1991-08-07', 'M', DATE '2016-05-12', 'ACTIVE',   85000);
INSERT INTO employees VALUES (109, 'Isla',    'Taylor',  DATE '1996-12-20', 'F', DATE '2021-01-15', 'ACTIVE',   50000);
INSERT INTO employees VALUES (110, 'Jack',    'Martin',  DATE '1989-06-03', 'M', DATE '2013-08-22', 'RESIGNED', 72000);

-- EMPLOYEE_DEPARTMENT
INSERT INTO employee_department (employee_id, department_id, start_date, end_date)
VALUES (101, 1, DATE '2018-06-01', NULL);
INSERT INTO employee_department (employee_id, department_id, start_date, end_date)
VALUES (102, 1, DATE '2015-03-15', NULL);
INSERT INTO employee_department (employee_id, department_id, start_date, end_date)
VALUES (103, 2, DATE '2017-09-20', NULL);
INSERT INTO employee_department (employee_id, department_id, start_date, end_date)
VALUES (104, 3, DATE '2012-01-10', NULL);
INSERT INTO employee_department (employee_id, department_id, start_date, end_date)
VALUES (105, 4, DATE '2020-07-01', NULL);
INSERT INTO employee_department (employee_id, department_id, start_date, end_date)
VALUES (106, 1, DATE '2010-11-05', DATE '2023-01-01');
INSERT INTO employee_department (employee_id, department_id, start_date, end_date)
VALUES (107, 2, DATE '2019-02-28', NULL);
INSERT INTO employee_department (employee_id, department_id, start_date, end_date)
VALUES (108, 3, DATE '2016-05-12', NULL);
INSERT INTO employee_department (employee_id, department_id, start_date, end_date)
VALUES (109, 5, DATE '2021-01-15', NULL);
INSERT INTO employee_department (employee_id, department_id, start_date, end_date)
VALUES (110, 4, DATE '2013-08-22', DATE '2022-06-01');

-- PROJECTS
INSERT INTO projects VALUES (1, 'ERP Implementation',  1, DATE '2023-01-01', DATE '2023-12-31', 500000);
INSERT INTO projects VALUES (2, 'HR Portal',           2, DATE '2023-03-01', NULL,              200000);
INSERT INTO projects VALUES (3, 'Budget Automation',   3, DATE '2022-06-01', DATE '2023-06-01', 150000);
INSERT INTO projects VALUES (4, 'Marketing Campaign',  4, DATE '2023-07-01', NULL,              300000);
INSERT INTO projects VALUES (5, 'Ops Dashboard',       5, DATE '2023-09-01', NULL,              250000);

-- EMPLOYEE_PROJECT
INSERT INTO employee_project (employee_id, project_id, role, hours_allocated)
VALUES (101, 1, 'Developer',      120);
INSERT INTO employee_project (employee_id, project_id, role, hours_allocated)
VALUES (102, 1, 'Tech Lead',      80);
INSERT INTO employee_project (employee_id, project_id, role, hours_allocated)
VALUES (103, 2, 'HR Analyst',     60);
INSERT INTO employee_project (employee_id, project_id, role, hours_allocated)
VALUES (104, 3, 'Finance Analyst',90);
INSERT INTO employee_project (employee_id, project_id, role, hours_allocated)
VALUES (105, 4, 'Marketing Exec', 100);
INSERT INTO employee_project (employee_id, project_id, role, hours_allocated)
VALUES (107, 2, 'HR Lead',        70);
INSERT INTO employee_project (employee_id, project_id, role, hours_allocated)
VALUES (108, 3, 'Accountant',     85);
INSERT INTO employee_project (employee_id, project_id, role, hours_allocated)
VALUES (109, 5, 'Ops Analyst',    110);
INSERT INTO employee_project (employee_id, project_id, role, hours_allocated)
VALUES (101, 5, 'Developer',      50);
INSERT INTO employee_project (employee_id, project_id, role, hours_allocated)
VALUES (102, 4, 'Consultant',     40);

COMMIT;


CREATE TABLE department_budget_summary (
    department_id NUMBER PRIMARY KEY REFERENCES department(department_id),
    total_allocated_budget NUMBER(15,2) DEFAULT 0,
    last_updated TIMESTAMP DEFAULT SYSTIMESTAMP
);

-- Insert initial baseline for existing departments
INSERT INTO department_budget_summary (department_id, total_allocated_budget)
SELECT department_id, 0 FROM department;

COMMIT;

/*

## Exercises

### Level 1 — Basic Queries
```
Q1. Display full name, salary and employment status of all employees
    ordered by salary descending.

Q2. Find all ACTIVE employees who joined after 2018.

Q3. Display department name and location for all departments.
```

---

### Level 2 — Joins
```
Q4. Display each employee's full name and their department name.
    Include employees not assigned to any department.

Q5. Display project name, department name and budget
    for all ongoing projects (end_date IS NULL).

Q6. Display employee full name, project name and their role
    for all employees working on projects.
```

---

### Level 3 — Aggregates
```
Q7. Find total salary expenditure per department.

Q8. Find the department with the highest number of ACTIVE employees.

Q9. Find employees who are working on more than 1 project.
```

---

### Level 4 — Stored Procedures
```
Q10. Write a procedure that accepts employee_id and prints
     their full profile — name, department, salary, status,
     and list of projects they are working on.

Q11. Write a procedure that accepts department_id and an
     optional status parameter, returns employee count
     and prints each employee's details.

Q12. Write a procedure that gives a salary hike to all ACTIVE
     employees of a given department by a given percentage,
     logs the old and new salary into salary_history table,
     and returns total number of employees updated.
```

---

### Level 5 — Triggers
```
Q13. Write a trigger that automatically logs old and new salary
     into salary_history whenever an employee's salary is updated.

Q14. Write a trigger that prevents inserting an employee
     with a salary less than 30000.

*/


DECLARE 
CURSOR C_HIGH_BUDGET IS SELECT PROJECT_NAME, BUDGET FROM PROJECTS WHERE BUDGET > 200000;
BEGIN
    FOR PROJ IN C_HIGH_BUDGET
    LOOP
        DBMS_OUTPUT.PUT_LINE('budget for '|| PROJ.PROJECT_NAME || 'is '|| PROJ.BUDGET);

    END LOOP;
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('EXCEPTION OCCURED');
            IF C_HIGH_BUDGET%ISOPEN THEN 
                CLOSE C_HIGH_BUDGET;
            END IF;
END;
/