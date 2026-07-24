/*
Q1. Display full name, salary and employment status of all employees
ordered by salary descending.
*/

SELECT FIRST_NAME||' '||LAST_NAME AS full_name,
SALARY,
EMPLOYMENT_STATUS
FROM EMPLOYEES
ORDER BY SALARY DESC;


/*
Q2. Find all ACTIVE employees who joined after 2018.
*/

SELECT * FROM EMPLOYEES
WHERE  LOWER(EMPLOYMENT_STATUS) = LOWER('ACTIVE') AND 
DATE_OF_JOINING >= TO_DATE('01-01-2019','DD-MM-YYYY');

/*
Q3. Display department name and location for all departments.
*/
SELECT DEPARTMENT_NAME,LOCATION
FROM DEPARTMENT;


/*
Q4. Display each employee's full name and their department name.
Include employees not assigned to any department.
*/

SELECT e.FIRST_NAME||' '||e.LAST_NAME AS full_name,
d.DEPARTMENT_NAME
FROM EMPLOYEES e
LEFT JOIN EMPLOYEE_DEPARTMENT ed USING(EMPLOYEE_ID)
JOIN DEPARTMENT d USING(DEPARTMENT_ID);

/*
Q5. Display project name, department name and budget
    for all ongoing projects (end_date IS NULL).
*/

SELECT p.PROJECT_NAME,
       d.DEPARTMENT_NAME,
       p.BUDGET
FROM PROJECTS p
LEFT JOIN DEPARTMENT d USING(DEPARTMENT_ID)
WHERE p.END_DATE IS NULL;

/*
Q6. Display employee full name, project name and their role
for all employees working on projects.
*/
SELECT e.FIRST_NAME||' '||e.LAST_NAME AS full_name,
p.PROJECT_NAME,
ep.ROLE
FROM EMPLOYEES e
LEFT JOIN EMPLOYEE_PROJECT ep USING(EMPLOYEE_ID)
JOIN PROJECTS p USING(PROJECT_ID);


/*
Q7. Find total salary expenditure per department.
*/

SELECT SUM(sal), name FROM

(SELECT e.SALARY AS sal,
UPPER(d.DEPARTMENT_NAME) AS name,
DEPARTMENT_ID AS department
FROM EMPLOYEES e
LEFT JOIN EMPLOYEE_DEPARTMENT ed USING(EMPLOYEE_ID)
JOIN DEPARTMENT d USING(DEPARTMENT_ID)) 

GROUP BY department, name;

/*
Q8. Find the department with the highest number of ACTIVE employees.
*/

SELECT COUNT(*) AS count_emp, name FROM

(SELECT EMPLOYEE_ID,
UPPER(d.DEPARTMENT_NAME) AS name,
DEPARTMENT_ID AS department
FROM EMPLOYEES e
LEFT JOIN EMPLOYEE_DEPARTMENT ed USING(EMPLOYEE_ID)
JOIN DEPARTMENT d USING(DEPARTMENT_ID))

GROUP BY department, name
ORDER BY count_emp DESC
FETCH FIRST 1 ROW ONLY;


/*
Q9. Find employees who are working on more than 1 project.
*/

SELECT EMPLOYEE_ID, COUNT(*) AS no_of_projects
-- FROM
-- (
-- SELECT EMPLOYEE_ID, e.FIRST_NAME||' '||e.LAST_NAME AS full_name, p.PROJECT_NAME AS p_name
-- FROM EMPLOYEE_PROJECT ep
-- JOIN EMPLOYEES e USING(EMPLOYEE_ID)
-- JOIN PROJECTS p using(PROJECT_ID)
-- )
FROM EMPLOYEE_PROJECT
GROUP BY EMPLOYEE_ID HAVING COUNT(*) >= 2;

/*
Q10. Write a procedure that accepts employee_id and prints
     their full profile — name, department, salary, status,
     and list of projects they are working on.
*/

CREATE OR REPLACE PROCEDURE PRINT_PROFILE(
    IN_EMP_ID IN INTEGER
)
IS
BEGIN
FOR data IN 
(
SELECT E.FIRST_NAME || ' ' || E.LAST_NAME AS FULL_NAME,
       D.DEPARTMENT_NAME as DEPARTMENT_NAME,
       E.SALARY AS SALARY,
       E.EMPLOYMENT_STATUS AS STATUS,
       LISTAGG(P.PROJECT_NAME || ' (' || EP.ROLE || ')', ' | ') 
           WITHIN GROUP (ORDER BY P.PROJECT_NAME) AS PROJECTS
FROM EMPLOYEES E 
JOIN EMPLOYEE_DEPARTMENT ED ON E.EMPLOYEE_ID   = ED.EMPLOYEE_ID
JOIN DEPARTMENT D           ON ED.DEPARTMENT_ID = D.DEPARTMENT_ID
LEFT JOIN EMPLOYEE_PROJECT EP    ON E.EMPLOYEE_ID   = EP.EMPLOYEE_ID
LEFT JOIN PROJECTS P             ON EP.PROJECT_ID   = P.PROJECT_ID
WHERE E.EMPLOYEE_ID = IN_EMP_ID
GROUP BY E.EMPLOYEE_ID,
         E.FIRST_NAME,
         E.LAST_NAME,
         D.DEPARTMENT_NAME,
         E.SALARY,
         E.EMPLOYMENT_STATUS
)
LOOP
    DBMS_OUTPUT.PUT_LINE('Name: '        ||data.FULL_NAME         ||CHR(10)||
                         'Department: '  ||data.DEPARTMENT_NAME   ||CHR(10)||
                         'Salary:INR '   ||data.SALARY            ||CHR(10)||
                         'Status: '      ||data.STATUS            ||CHR(10)||
                         'Projects: '    ||data.PROJECTS          ||CHR(10)||CHR(10)) ;

END LOOP;
END PRINT_PROFILE;
/

SET SERVEROUTPUT ON;
EXECUTE PRINT_PROFILE(101);


COMMIT;

/*
Q11. Write a procedure that accepts department_id and an
     optional status parameter, returns employee count
     and prints each employee's details
*/

CREATE OR REPLACE PROCEDURE GET_EMPLOYEES_BY_DEPARTMENT(
    IN_DEPT_ID   IN INTEGER  DEFAULT NULL,
    IN_DEPT_NAME IN VARCHAR2 DEFAULT NULL,
    IN_STATUS    IN VARCHAR2 DEFAULT 'ACTIVE',
    OUT_COUNT    OUT INTEGER
)
IS
BEGIN
    IF IN_DEPT_ID IS NULL AND IN_DEPT_NAME IS NULL THEN
        DBMS_OUTPUT.PUT_LINE('ERROR: Enter either dept_id or dept_name');
        RETURN;
    END IF;

    -- COUNT return to OUT_COUNT
    SELECT COUNT(*) INTO OUT_COUNT
    FROM EMPLOYEES E
    JOIN EMPLOYEE_DEPARTMENT ED ON E.EMPLOYEE_ID    = ED.EMPLOYEE_ID
    JOIN DEPARTMENT D           ON ED.DEPARTMENT_ID = D.DEPARTMENT_ID
    WHERE
        ((IN_DEPT_ID   IS NOT NULL AND D.DEPARTMENT_ID          = IN_DEPT_ID)
        OR
        (IN_DEPT_NAME  IS NOT NULL AND UPPER(D.DEPARTMENT_NAME) = UPPER(IN_DEPT_NAME)))
        AND UPPER(E.EMPLOYMENT_STATUS) = UPPER(IN_STATUS);

    -- DISPLAY FEATURE
    FOR data IN (
        SELECT E.FIRST_NAME || ' ' || E.LAST_NAME AS FULL_NAME,
               D.DEPARTMENT_NAME                  AS DEPARTMENT_NAME,
               E.SALARY                           AS SALARY,
               E.EMPLOYMENT_STATUS                AS STATUS,
               LISTAGG(P.PROJECT_NAME || ' (' || EP.ROLE || ')', ' | ')
                   WITHIN GROUP (ORDER BY P.PROJECT_NAME) AS PROJECTS
        FROM EMPLOYEES E
        JOIN EMPLOYEE_DEPARTMENT ED  ON E.EMPLOYEE_ID    = ED.EMPLOYEE_ID
        JOIN DEPARTMENT D            ON ED.DEPARTMENT_ID = D.DEPARTMENT_ID
        LEFT JOIN EMPLOYEE_PROJECT EP ON E.EMPLOYEE_ID   = EP.EMPLOYEE_ID  -- ← LEFT
        LEFT JOIN PROJECTS P          ON EP.PROJECT_ID   = P.PROJECT_ID    -- ← LEFT
        WHERE ((IN_DEPT_ID   IS NOT NULL AND D.DEPARTMENT_ID          = IN_DEPT_ID)
        OR
        (IN_DEPT_NAME  IS NOT NULL AND UPPER(D.DEPARTMENT_NAME) = UPPER(IN_DEPT_NAME)))
        AND 
        UPPER(E.EMPLOYMENT_STATUS) = UPPER(IN_STATUS)

        GROUP BY E.EMPLOYEE_ID, E.FIRST_NAME, E.LAST_NAME,
                 D.DEPARTMENT_NAME, E.SALARY, E.EMPLOYMENT_STATUS
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(
            'Name: '     || data.FULL_NAME       || CHR(10) ||
            'Dept: '     || data.DEPARTMENT_NAME || CHR(10) ||
            'Salary: '   || data.SALARY          || CHR(10) ||
            'Status: '   || data.STATUS          || CHR(10) ||
            'Projects: ' || NVL(data.PROJECTS, 'No Projects Assigned')
        );
        DBMS_OUTPUT.PUT_LINE(CHR(10));
    END LOOP;

EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
END GET_EMPLOYEES_BY_DEPARTMENT;
/



SET SERVEROUTPUT ON;
DECLARE 
    V_OUTPUT INTEGER;
BEGIN
    GET_EMPLOYEES_BY_DEPARTMENT( IN_DEPT_ID => 2,OUT_COUNT => V_OUTPUT);
    DBMS_OUTPUT.PUT_LINE('____________________________');
    DBMS_OUTPUT.PUT_LINE('EMPLOYEE_COUNT: ' || V_OUTPUT);
END;
/


/*
Q12. Write a procedure that gives a salary hike to all ACTIVE
     employees of a given department by a given percentage,
     logs the old and new salary into salary_history table,
     and returns total number of employees updated.
*/

CREATE OR REPLACE PROCEDURE INCREMENT_EMPLOYEES(
    IN_DEPT_ID      IN  INTEGER  DEFAULT NULL,
    IN_DEPT_NAME    IN  VARCHAR2 DEFAULT NULL,
    IN_INC_PERCENT  IN  NUMBER,
    OUT_COUNT       OUT INTEGER   -- ← return count
)
IS
    VAR_MULTIPLIER  NUMBER;
    VAR_CHK_DEPT    INTEGER;
BEGIN
    -- Validation 1: at least one dept input
    IF IN_DEPT_ID IS NULL AND IN_DEPT_NAME IS NULL THEN
        DBMS_OUTPUT.PUT_LINE('ERROR: Enter at least one of [IN_DEPT_ID or IN_DEPT_NAME]');
        RETURN;
    END IF;

    -- Validation 2: not both inputs simultaneously
    IF IN_DEPT_ID IS NOT NULL AND IN_DEPT_NAME IS NOT NULL THEN
        DBMS_OUTPUT.PUT_LINE('ERROR: Enter only one of [IN_DEPT_ID or IN_DEPT_NAME]');
        RETURN;
    END IF;

    -- Validation 3: percentage range
    IF IN_INC_PERCENT < 1 OR IN_INC_PERCENT > 100 THEN
        DBMS_OUTPUT.PUT_LINE('ERROR: Percentage must be between 1 and 100');
        RETURN;
    END IF;

    -- Validation 4: department exists
    SELECT COUNT(*) INTO VAR_CHK_DEPT
    FROM DEPARTMENT
    WHERE (IN_DEPT_ID   IS NOT NULL AND DEPARTMENT_ID            = IN_DEPT_ID)
    OR    (IN_DEPT_NAME IS NOT NULL AND UPPER(DEPARTMENT_NAME)   = UPPER(IN_DEPT_NAME));

    IF VAR_CHK_DEPT = 0 THEN
        DBMS_OUTPUT.PUT_LINE('ERROR: Department does not exist');
        RETURN;
    END IF;

    VAR_MULTIPLIER := 1 + (IN_INC_PERCENT / 100);

    -- Log into SALARY_HISTORY before updating
    INSERT INTO SALARY_HISTORY(EMPLOYEE_ID, OLD_SALARY, NEW_SALARY)
    SELECT E.EMPLOYEE_ID, E.SALARY, E.SALARY * VAR_MULTIPLIER
    FROM EMPLOYEES E
    JOIN EMPLOYEE_DEPARTMENT ED ON E.EMPLOYEE_ID    = ED.EMPLOYEE_ID
    JOIN DEPARTMENT D           ON ED.DEPARTMENT_ID = D.DEPARTMENT_ID
    WHERE ((IN_DEPT_ID   IS NOT NULL AND D.DEPARTMENT_ID          = IN_DEPT_ID)
    OR     (IN_DEPT_NAME IS NOT NULL AND UPPER(D.DEPARTMENT_NAME) = UPPER(IN_DEPT_NAME)))
    AND UPPER(E.EMPLOYMENT_STATUS) = 'ACTIVE';

    -- Update salary in one statement
    UPDATE EMPLOYEES E SET E.SALARY = E.SALARY * VAR_MULTIPLIER
    WHERE UPPER(E.EMPLOYMENT_STATUS) = 'ACTIVE'
    AND E.EMPLOYEE_ID IN (
        SELECT ED.EMPLOYEE_ID
        FROM EMPLOYEE_DEPARTMENT ED
        JOIN DEPARTMENT D ON ED.DEPARTMENT_ID = D.DEPARTMENT_ID
        WHERE (IN_DEPT_ID   IS NOT NULL AND D.DEPARTMENT_ID          = IN_DEPT_ID)
        OR    (IN_DEPT_NAME IS NOT NULL AND UPPER(D.DEPARTMENT_NAME) = UPPER(IN_DEPT_NAME))
    );

    -- Capture count automatically
    OUT_COUNT := SQL%ROWCOUNT;

    IF OUT_COUNT = 0 THEN
        DBMS_OUTPUT.PUT_LINE('No ACTIVE employees found in this department');
        RETURN;
    END IF;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Salary updated for ' || OUT_COUNT || ' employee(s)');

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
END INCREMENT_EMPLOYEES;
/

-- Call it
SET SERVEROUTPUT ON;
DECLARE
    V_COUNT INTEGER;
BEGIN
    INCREMENT_EMPLOYEES(
        IN_DEPT_ID     => 1,
        IN_INC_PERCENT => 20,
        OUT_COUNT      => V_COUNT
    );
END;
/


/*
Q13. Write a trigger that automatically logs old and new salary
     into salary_history whenever an employee's salary is updated.
*/


CREATE OR REPLACE TRIGGER ADD_SALARY_HISTORY_AFT_UPD
AFTER 
UPDATE 
ON EMPLOYEES
-- FOR EACH ROW
FOR EACH ROW
WHEN (OLD.SALARY <> NEW.SALARY)
DECLARE

BEGIN

INSERT INTO SALARY_HISTORY(EMPLOYEE_ID,OLD_SALARY,NEW_SALARY, CHANGED_AT)
VALUES (:OLD.EMPLOYEE_ID,:OLD.SALARY,:NEW.SALARY, CURRENT_TIMESTAMP);


END ADD_SALARY_HISTORY;
/

UPDATE EMPLOYEES SET SALARY = 85000 WHERE EMPLOYEE_ID = 101;
COMMIT;

SELECT * FROM SALARY_HISTORY;

/*
Q14. Write a trigger that prevents inserting an employee
     with a salary less than 30000.
*/

CREATE OR REPLACE TRIGGER CHECK_SALARY_BEF_INS
BEFORE
INSERT 
ON EMPLOYEES
FOR EACH ROW
DECLARE
BEGIN
IF :NEW.SALARY <= 30000 THEN 
 RAISE_APPLICATION_ERROR(-20001,'Salary cannot be lesser than 30000. Provided : '||:NEW.SALARY);
END IF;
END CHECK_SALARY_BEF_INS;
/


/*
Exercise 1: The Audit Trail Trigger
*/

CREATE OR REPLACE TRIGGER ADD_SALARY_HISTORY
AFTER 
UPDATE 
ON EMPLOYEES
-- FOR EACH ROW -- Row level
FOR EACH ROW
WHEN (OLD.SALARY <> NEW.SALARY)
DECLARE

BEGIN

INSERT INTO SALARY_HISTORY(EMPLOYEE_ID,OLD_SALARY,NEW_SALARY, CHANGED_AT)
VALUES (:OLD.EMPLOYEE_ID,:OLD.SALARY,:NEW.SALARY, CURRENT_TIMESTAMP);


END ADD_SALARY_HISTORY;
/

UPDATE EMPLOYEES SET SALARY = 85000 WHERE EMPLOYEE_ID = 101;
COMMIT;

SELECT * FROM SALARY_HISTORY;

/*
Exercise - 2: The Data Integrity Safeguard
*/

CREATE OR REPLACE TRIGGER VALIDATE_PROJECT_ID
BEFORE
INSERT 
ON EMPLOYEE_PROJECT
FOR EACH ROW 
DECLARE
VAR_PROJECT_NAME PROJECTS.PROJECT_NAME%TYPE DEFAULT NULL;
VAR_END_DATE PROJECTS.END_DATE%TYPE DEFAULT NULL;
BEGIN

SELECT PROJECT_NAME, END_DATE INTO VAR_PROJECT_NAME , VAR_END_DATE
FROM PROJECTS WHERE PROJECT_ID = :NEW.PROJECT_ID;

IF VAR_END_DATE < SYSDATE THEN 
    RAISE_APPLICATION_ERROR(-20001,'Cannot assign employees to __'||VAR_PROJECT_NAME||'__ that ended on: __'||VAR_END_DATE||'__');
END IF;    

END VALIDATE_PROJECT_ID;
/


INSERT INTO employee_project (employee_id, project_id, role, hours_allocated)
VALUES (102, 1, 'Temporary Consultant', 10);


/*
Exercise 3: The Aggregation Maintenance Trigger
*/

CREATE OR REPLACE TRIGGER MAINTAIN_DEPT_BUDGET
AFTER INSERT OR DELETE OR UPDATE ON PROJECTS
FOR EACH ROW
BEGIN
    
    IF INSERTING THEN
        -- Safely add the new budget (treating NULL as 0)
        UPDATE DEPARTMENT_BUDGET_SUMMARY 
        SET TOTAL_ALLOCATED_BUDGET = TOTAL_ALLOCATED_BUDGET + NVL(:NEW.BUDGET, 0)
        WHERE DEPARTMENT_ID = :NEW.DEPARTMENT_ID;
        
    ELSIF DELETING THEN
        -- Safely subtract the old budget
        UPDATE DEPARTMENT_BUDGET_SUMMARY 
        SET TOTAL_ALLOCATED_BUDGET = TOTAL_ALLOCATED_BUDGET - NVL(:OLD.BUDGET, 0)
        WHERE DEPARTMENT_ID = :OLD.DEPARTMENT_ID;
        
    ELSIF UPDATING THEN 
        -- Step 1: Undo the old footprint
        UPDATE department_budget_summary 
        SET total_allocated_budget = total_allocated_budget - NVL(:OLD.budget, 0)
        WHERE department_id = :OLD.department_id;

        -- Step 2: Redo the new footprint (Fixed the minus sign to a plus sign!)
        UPDATE department_budget_summary 
        SET total_allocated_budget = total_allocated_budget + NVL(:NEW.budget, 0)
        WHERE department_id = :NEW.department_id;
        
    END IF;

END MAINTAIN_DEPT_BUDGET;
/

