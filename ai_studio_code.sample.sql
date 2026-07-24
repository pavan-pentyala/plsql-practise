/* =====================================================================
   PART 1: DDL & SCHEMA DESIGN (MySQL Equivalents)
   ---------------------------------------------------------------------
   Differences from Oracle:
   1. VARCHAR2 -> VARCHAR
   2. NUMBER -> INT or DECIMAL
   3. GENERATED ALWAYS AS IDENTITY -> AUTO_INCREMENT
   4. DATE 'YYYY-MM-DD' -> Just use standard string 'YYYY-MM-DD'
   5. SYSTIMESTAMP -> CURRENT_TIMESTAMP
====================================================================== */

CREATE TABLE department (
    department_id   INT PRIMARY KEY,
    department_name VARCHAR(50) NOT NULL,
    location        VARCHAR(50)
);

CREATE TABLE employees (
    employee_id       INT PRIMARY KEY,
    first_name        VARCHAR(50) NOT NULL,
    last_name         VARCHAR(50) NOT NULL,
    date_of_birth     DATE,
    gender            VARCHAR(10),
    date_of_joining   DATE,
    employment_status VARCHAR(10) CHECK (employment_status IN ('ACTIVE','INACTIVE','RESIGNED')),
    salary            DECIMAL(10,2)
);

CREATE TABLE employee_department (
    emp_dept_id     INT AUTO_INCREMENT PRIMARY KEY,
    employee_id     INT,
    department_id   INT,
    start_date      DATE,
    end_date        DATE,
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id),
    FOREIGN KEY (department_id) REFERENCES department(department_id)
);

CREATE TABLE projects (
    project_id      INT PRIMARY KEY,
    project_name    VARCHAR(100) NOT NULL,
    department_id   INT,
    start_date      DATE,
    end_date        DATE,
    budget          DECIMAL(12,2),
    FOREIGN KEY (department_id) REFERENCES department(department_id)
);

CREATE TABLE employee_project (
    emp_project_id  INT AUTO_INCREMENT PRIMARY KEY,
    employee_id     INT,
    project_id      INT,
    role            VARCHAR(50),
    hours_allocated INT,
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id),
    FOREIGN KEY (project_id) REFERENCES projects(project_id)
);

CREATE TABLE salary_history (
    history_id      INT AUTO_INCREMENT PRIMARY KEY,
    employee_id     INT,
    old_salary      DECIMAL(10,2),
    new_salary      DECIMAL(10,2),
    changed_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id)
);

CREATE TABLE department_budget_summary (
    department_id INT PRIMARY KEY,
    total_allocated_budget DECIMAL(15,2) DEFAULT 0,
    last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (department_id) REFERENCES department(department_id)
);


/* =====================================================================
   PART 2: BASIC QUERIES, JOINS, AND AGGREGATES
   ---------------------------------------------------------------------
   Differences from Oracle:
   1. String Concatenation: || becomes CONCAT()
   2. FETCH FIRST 1 ROW ONLY becomes LIMIT 1
====================================================================== */

-- Q1. Display full name, salary
SELECT CONCAT(first_name, ' ', last_name) AS full_name, salary, employment_status
FROM employees
ORDER BY salary DESC;

-- Q2. Find ACTIVE employees joined after 2018
SELECT * FROM employees
WHERE LOWER(employment_status) = 'active' 
AND date_of_joining >= '2019-01-01';

-- Q7. Total salary expenditure per department
SELECT SUM(e.salary) AS total_sal, UPPER(d.department_name) AS dept_name
FROM employees e
LEFT JOIN employee_department ed USING(employee_id)
JOIN department d USING(department_id)
GROUP BY d.department_id, UPPER(d.department_name);

-- Q8. Department with highest ACTIVE employees (Using LIMIT 1)
SELECT COUNT(*) AS count_emp, UPPER(d.department_name) AS name
FROM employees e
LEFT JOIN employee_department ed USING(employee_id)
JOIN department d USING(department_id)
WHERE UPPER(e.employment_status) = 'ACTIVE'
GROUP BY d.department_id, UPPER(d.department_name)
ORDER BY count_emp DESC
LIMIT 1;


/* =====================================================================
   PART 3: STORED PROCEDURES & CURSORS
   ---------------------------------------------------------------------
   Differences from Oracle:
   1. DELIMITER: MySQL requires changing the delimiter (//) to write blocks.
   2. DBMS_OUTPUT: MySQL does NOT have a console print function. We use 
      standard SELECT statements to return result sets to the client.
   3. LISTAGG: Becomes GROUP_CONCAT.
   4. NVL: Becomes IFNULL.
   5. SYS_REFCURSOR: MySQL does not use REF CURSORS. If a procedure 
      runs a SELECT statement, it automatically returns the table to the user.
====================================================================== */

DELIMITER //

-- Q10. Print Profile (Using SELECT instead of DBMS_OUTPUT)
DROP PROCEDURE IF EXISTS PRINT_PROFILE //
CREATE PROCEDURE PRINT_PROFILE(IN in_emp_id INT)
BEGIN
    SELECT 
        CONCAT(e.first_name, ' ', e.last_name) AS full_name,
        d.department_name,
        e.salary,
        e.employment_status,
        GROUP_CONCAT(CONCAT(p.project_name, ' (', ep.role, ')') SEPARATOR ' | ') AS projects
    FROM employees e 
    JOIN employee_department ed ON e.employee_id = ed.employee_id
    JOIN department d ON ed.department_id = d.department_id
    LEFT JOIN employee_project ep ON e.employee_id = ep.employee_id
    LEFT JOIN projects p ON ep.project_id = p.project_id
    WHERE e.employee_id = in_emp_id
    GROUP BY e.employee_id, e.first_name, e.last_name, d.department_name, e.salary, e.employment_status;
END //

-- Cursor Exercise 4 (SYS_REFCURSOR Alternative)
-- In Oracle you had to pass an OUT SYS_REFCURSOR. 
-- In MySQL, you just SELECT the data, and it returns instantly.
DROP PROCEDURE IF EXISTS GET_DEPARTMENT_HEADCOUNT //
CREATE PROCEDURE GET_DEPARTMENT_HEADCOUNT(IN in_dept_id INT)
BEGIN
    SELECT CONCAT(e.first_name, ' ', e.last_name) AS full_name, e.salary
    FROM employees e
    INNER JOIN employee_department ed ON ed.employee_id = e.employee_id
    WHERE ed.department_id = in_dept_id;
END //


/* =====================================================================
   PART 4: FUNCTIONS
   ---------------------------------------------------------------------
   Differences from Oracle:
   1. MONTHS_BETWEEN: Becomes TIMESTAMPDIFF(MONTH, date1, date2).
   2. TABLE-VALUED & PIPELINED FUNCTIONS: **MySQL DOES NOT SUPPORT THESE.**
      In MySQL, Functions MUST return a single scalar value (like INT or VARCHAR). 
      If you need to return a table, you MUST use a Stored Procedure. 
      (I have converted your Pipelined function to a Procedure below).
====================================================================== */

-- Exercise 1: Scalar Function (Age)
DROP FUNCTION IF EXISTS GET_AGE //
CREATE FUNCTION GET_AGE(in_emp_id INT) 
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE var_age INT;
    SELECT FLOOR(TIMESTAMPDIFF(MONTH, date_of_birth, CURDATE()) / 12) INTO var_age 
    FROM employees WHERE employee_id = in_emp_id;
    RETURN var_age;
END //

-- Exercise 1 (Pipelined Function Alternative)
-- Since MySQL cannot return a TABLE from a FUNCTION, we use a PROCEDURE.
DROP PROCEDURE IF EXISTS GET_PROJECT_TEAM //
CREATE PROCEDURE GET_PROJECT_TEAM(IN in_project_id INT)
BEGIN
    SELECT 
        e.employee_id,
        CONCAT(e.first_name, ' ', e.last_name) AS full_name,
        ep.role
    FROM employees e 
    INNER JOIN employee_project ep USING(employee_id)
    WHERE ep.project_id = in_project_id;
END //


/* =====================================================================
   PART 5: TRIGGERS
   ---------------------------------------------------------------------
   Differences from Oracle:
   1. RAISE_APPLICATION_ERROR: Becomes SIGNAL SQLSTATE '45000'.
   2. MULTI-EVENT TRIGGERS: Oracle allows `AFTER INSERT OR UPDATE OR DELETE`.
      MySQL DOES NOT. You must write 3 separate triggers in MySQL.
====================================================================== */

-- Q13. Audit Trail Trigger (Log Salary Changes)
DROP TRIGGER IF EXISTS ADD_SALARY_HISTORY_AFT_UPD //
CREATE TRIGGER ADD_SALARY_HISTORY_AFT_UPD
AFTER UPDATE ON employees
FOR EACH ROW
BEGIN
    -- MySQL doesn't have a WHEN clause in the trigger definition, 
    -- so we put the logic inside an IF block.
    IF OLD.salary <> NEW.salary THEN
        INSERT INTO salary_history(employee_id, old_salary, new_salary, changed_at)
        VALUES (OLD.employee_id, OLD.salary, NEW.salary, CURRENT_TIMESTAMP);
    END IF;
END //

-- Q14. Data Integrity Trigger (Prevent low salary insert)
DROP TRIGGER IF EXISTS CHECK_SALARY_BEF_INS //
CREATE TRIGGER CHECK_SALARY_BEF_INS
BEFORE INSERT ON employees
FOR EACH ROW
BEGIN
    IF NEW.salary <= 30000 THEN 
        -- This is the MySQL equivalent of RAISE_APPLICATION_ERROR
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Salary cannot be lesser than 30000.';
    END IF;
END //

DELIMITER ;