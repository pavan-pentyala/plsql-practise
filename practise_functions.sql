/*Exercise 1 — Basics
Write a function get_employee_age that takes an employee_id and 
returns their current age in years as a NUMBER.
*/
CREATE OR REPLACE FUNCTION GET_AGE(
    IN_EMP_ID IN INTEGER
)
RETURN INTEGER
AS
VAR_AGE INTEGER;
BEGIN
    SELECT FLOOR(MONTHS_BETWEEN(SYSDATE, DATE_OF_BIRTH) / 12) INTO VAR_AGE FROM EMPLOYEES
    WHERE EMPLOYEE_ID = IN_EMP_ID;

    RETURN VAR_AGE;
END GET_AGE;
/

SELECT EMPLOYEE_ID, GET_AGE(EMPLOYEE_ID) AS AGE FROM EMPLOYEES;

/*
Exercise 2 — Conditional Logic
Write a function get_employment_label that takes an employee_id and 
returns 'Veteran' if they've been with the company for more than 10 years, 
'Experienced' for more than 5 years, and 'Junior' for anything else. Base it on date_of_joining.
*/
CREATE OR REPLACE FUNCTION GET_EXP(
    IN_EMP_ID IN INTEGER
)
RETURN VARCHAR2
AS
VAR_EXP INTEGER;
BEGIN
    SELECT FLOOR(MONTHS_BETWEEN(SYSDATE, DATE_OF_JOINING) / 12) INTO VAR_EXP FROM EMPLOYEES
    WHERE EMPLOYEE_ID = IN_EMP_ID;

    IF VAR_EXP >= 10 THEN RETURN 'Veteran';
    ELSIF VAR_EXP >= 5 THEN RETURN 'Experienced';
    ELSE RETURN 'JUNIOR';
    END IF;
    
END GET_EXP;
/

SELECT EMPLOYEE_ID, GET_EXP(EMPLOYEE_ID) AS AGE FROM EMPLOYEES;

/* Exercise 3 — Cross Table
-- Write a function get_department_name that takes an employee_id and 
returns the name of the department they currently belong to. 
Use employee_department and department tables. "Currently" means end_date IS NULL.
*/
CREATE OR REPLACE FUNCTION GET_DEPT_NAME(
    IN_EMP_ID INTEGER
)
RETURN VARCHAR2
AS
VAR_DEPT_NAME DEPARTMENT.DEPARTMENT_NAME%TYPE;
BEGIN
    SELECT INITCAP(D.DEPARTMENT_NAME) INTO VAR_DEPT_NAME
    FROM EMPLOYEES E
    JOIN EMPLOYEE_DEPARTMENT ED USING(EMPLOYEE_ID)
    JOIN DEPARTMENT D USING(DEPARTMENT_ID)
    WHERE EMPLOYEE_ID = IN_EMP_ID;

    RETURN VAR_DEPT_NAME;

END GET_DEPT_NAME;
/

SELECT GET_DEPT_NAME(EMPLOYEE_ID), EMPLOYEE_ID FROM EMPLOYEES;

/* Exercise 4 — Aggregation
Write a function get_total_hours that takes a project_id and 
returns the total hours allocated across all employees on that project from employee_project.
*/

CREATE OR REPLACE FUNCTION GET_EMP_HRS_BY_PROJECT(
    IN_PROJECT_ID INTEGER
)
RETURN EMPLOYEE_PROJECT.HOURS_ALLOCATED%TYPE 
AS
VAR_HRS EMPLOYEE_PROJECT.HOURS_ALLOCATED%TYPE;
BEGIN
    SELECT SUM(HOURS_ALLOCATED) INTO VAR_HRS
    FROM EMPLOYEE_PROJECT
    WHERE PROJECT_ID = IN_PROJECT_ID;

    RETURN VAR_HRS;
END GET_EMP_HRS_BY_PROJECT;
/

SELECT GET_EMP_HRS_BY_PROJECT(PROJECT_ID), PROJECT_ID FROM PROJECTS;

/*
Exercise 1 — Basic Table Function
Write a table function get_high_earners that takes a p_min_salary IN NUMBER and 
returns all employees earning above that salary. Return employee_id, full_name and salary.
*/

CREATE OR REPLACE TYPE HIGH_EARNERS_TABLE_ROW AS OBJECT (
    EMP_ID NUMBER,
    FULL_NAME VARCHAR2(100),
    SALARY NUMBER(10,2)
);
/

CREATE OR REPLACE TYPE HIGH_EARNERS_TABLE AS TABLE OF HIGH_EARNERS_TABLE_ROW;
/

CREATE OR REPLACE FUNCTION GET_HIGH_EARNER (
    IN_SALARY EMPLOYEES.SALARY%TYPE
)
RETURN HIGH_EARNERS_TABLE
AS
    VAR_INDEX NUMBER := 1;
    VAR_RESULT HIGH_EARNERS_TABLE := HIGH_EARNERS_TABLE();
BEGIN
    FOR EMP IN(
    SELECT EMPLOYEE_ID,
           FIRST_NAME ||' ' ||  LAST_NAME AS FULL_NAME,
           SALARY
    FROM EMPLOYEES
    WHERE SALARY >= IN_SALARY
    ) 
    LOOP
        VAR_RESULT.EXTEND;
        VAR_RESULT(VAR_INDEX) := HIGH_EARNERS_TABLE_ROW(
                                    EMP.EMPLOYEE_ID,
                                    EMP.FULL_NAME,
                                    EMP.SALARY
                                );
        VAR_INDEX := VAR_INDEX + 1;
    END LOOP;

    RETURN VAR_RESULT;
END GET_HIGH_EARNER;
/

SELECT * FROM TABLE(GET_HIGH_EARNER(50000));

/*
Exercise 2 — Cross Table
Write a table function get_project_team that takes a p_project_id and 
returns all employees working on that project with their employee_id, full_name and role from employee_project.
*/

CREATE OR REPLACE TYPE PROJECT_TEAM_TBL_ROW AS OBJECT(
    EMP_ID INTEGER,
    EMP_NAME VARCHAR2(100),
    PROJECT_ROLE VARCHAR2(100)
);
/

CREATE OR REPLACE TYPE PROJECT_TEAM_TBL AS TABLE OF PROJECT_TEAM_TBL_ROW;
/

CREATE OR REPLACE FUNCTION GET_PROJECT_TEAM(
    IN_PROJECT_ID PROJECTS.PROJECT_ID%TYPE
)
RETURN PROJECT_TEAM_TBL
AS
    VAR_RESULT PROJECT_TEAM_TBL := PROJECT_TEAM_TBL();
    VAR_INDEX INTEGER := 1;
BEGIN
    FOR EMP IN (
    SELECT EMPLOYEE_ID,
           FIRST_NAME||' '||LAST_NAME AS FULL_NAME,
           EP.ROLE AS ROLE
    FROM EMPLOYEES E 
    INNER JOIN EMPLOYEE_PROJECT EP USING(EMPLOYEE_ID)
    WHERE PROJECT_ID = IN_PROJECT_ID
    )
    LOOP
        VAR_RESULT.EXTEND;
        VAR_RESULT(VAR_INDEX) := PROJECT_TEAM_TBL_ROW(
                                    EMP.EMPLOYEE_ID,
                                    EMP.FULL_NAME,
                                    EMP.ROLE
        );
        VAR_INDEX := VAR_INDEX+1;
    END LOOP;

    RETURN VAR_RESULT;
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('exception occured.');

END GET_PROJECT_TEAM;
/

SET SERVEROUTPUT ON;
SELECT * FROM TABLE(GET_PROJECT_TEAM(6));


CREATE OR REPLACE FUNCTION GET_PROJECT_TEAM_PIPED(
    IN_PROJECT_ID PROJECTS.PROJECT_ID%TYPE
)
RETURN PROJECT_TEAM_TBL
PIPELINED
AS
BEGIN
    FOR EMP IN (
    SELECT EMPLOYEE_ID,
           FIRST_NAME||' '||LAST_NAME AS FULL_NAME,
           EP.ROLE AS ROLE
    FROM EMPLOYEES E 
    INNER JOIN EMPLOYEE_PROJECT EP USING(EMPLOYEE_ID)
    WHERE PROJECT_ID = IN_PROJECT_ID
    )
    LOOP
       PIPE ROW(PROJECT_TEAM_TBL_ROW(
                                    EMP.EMPLOYEE_ID,
                                    EMP.FULL_NAME,
                                    EMP.ROLE
        ));
        
    END LOOP;

    RETURN ;
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('exception occured.');

END GET_PROJECT_TEAM_PIPED;
/


SELECT * FROM TABLE(GET_PROJECT_TEAM_PIPED(1));



SELECT SUM(P.BUDGET), DEPARTMENT_NAME, DEPARTMENT_ID
FROM PROJECTS P 
LEFT JOIN DEPARTMENT D USING(DEPARTMENT_ID)
GROUP BY DEPARTMENT_ID;