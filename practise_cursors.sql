/*
Exercise 1 — Implicit Cursor
Write a PL/SQL block that deletes all INACTIVE employees from the employees table and 
prints how many rows were deleted using implicit cursor attributes.
*/
BEGIN
    DELETE FROM EMPLOYEES
    WHERE LOWER(EMPLOYMENT_STATUS) = 'inactive';
    

    IF SQL%NOTFOUND THEN DBMS_OUTPUT.PUT_LINE('NO inactive EMPLOYEES');
    ELSE DBMS_OUTPUT.PUT_LINE('EMPLOYEES DELETED: '||SQL%ROWCOUNT);
    END IF;
END;
/

/*
Exercise 2 — Explicit Cursor
Write a PL/SQL block using a full explicit cursor (OPEN/FETCH/CLOSE, no FOR loop) 
that fetches all employees whose salary is above 60000 and prints their full name and salary.
*/

DECLARE
    CURSOR C_GET_EMP_WITH_60K_PLUS IS
        SELECT FIRST_NAME||' '||LAST_NAME AS FULL_NAME,
        SALARY
        FROM EMPLOYEES WHERE SALARY > 60000;

VAR_FULL_NAME VARCHAR(100);
VAR_SALARY EMPLOYEES.SALARY%TYPE;
BEGIN
    OPEN C_GET_EMP_WITH_60K_PLUS;

    LOOP
        FETCH C_GET_EMP_WITH_60K_PLUS INTO VAR_FULL_NAME, VAR_SALARY;
        EXIT WHEN C_GET_EMP_WITH_60K_PLUS%NOTFOUND;

        DBMS_OUTPUT.PUT_LINE('NAME: '  ||VAR_FULL_NAME||CHR(10)   ||
                             'SALARY: '||VAR_SALARY   ||CHR(10));

    END LOOP;

    CLOSE C_GET_EMP_WITH_60K_PLUS;

    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('EXCEPTION OCCURED');
            IF C_GET_EMP_WITH_60K_PLUS%ISOPEN THEN 
                CLOSE C_GET_EMP_WITH_60K_PLUS;
            END IF;
    
END;
/

/*
Exercise 3 — Parameterized Cursor
Write a PL/SQL block with a parameterized cursor that accepts a department_id and 
prints the full name and role of all employees in that department from employee_project. 
Call it twice with two different department IDs.
*/

DECLARE 
    CURSOR C_GET_EMPLOYEES_BY_DEPT(IN_DEPT_ID INTEGER) IS
        SELECT E.FIRST_NAME||' '||E.LAST_NAME AS FULL_NAME,
               EP.ROLE AS ROLE
        FROM EMPLOYEE_DEPARTMENT ED
        INNER JOIN EMPLOYEES E ON ED.EMPLOYEE_ID = E.EMPLOYEE_ID
        INNER JOIN EMPLOYEE_PROJECT EP ON EP.EMPLOYEE_ID = E.EMPLOYEE_ID
        WHERE ED.DEPARTMENT_ID = IN_DEPT_ID;
BEGIN

    FOR EMP IN C_GET_EMPLOYEES_BY_DEPT(1)
    LOOP
        DBMS_OUTPUT.PUT_LINE('EMP NAME: '||EMP.FULL_NAME||CHR(10)||
                             'ROLE: '    ||EMP.ROLE     ||CHR(10));
    END LOOP;
    
    FOR EMP IN C_GET_EMPLOYEES_BY_DEPT(2)
    LOOP
        DBMS_OUTPUT.PUT_LINE('EMP NAME: '||EMP.FULL_NAME||CHR(10)||
                             'ROLE: '    ||EMP.ROLE     ||CHR(10));
    END LOOP;
END;
/

/*Exercise 4: 
Write a procedure get_department_headcount that takes a p_department_id IN parameter and 
returns a SYS_REFCURSOR with each employee's full_name 
and salary in that department. Then write a separate anonymous block that calls the procedure and prints the results.
*/

CREATE OR REPLACE PROCEDURE GET_DEPARTMENT_HEADCOUNT(
    IN_DEPT_ID IN DEPARTMENT.DEPARTMENT_ID%TYPE,
    OUT_CURSOR OUT SYS_REFCURSOR
)
IS 
BEGIN
    OPEN OUT_CURSOR FOR 
        SELECT E.FIRST_NAME||' '||E.LAST_NAME AS FULL_NAME,
        E.SALARY AS SAL
        FROM EMPLOYEES E
        INNER JOIN EMPLOYEE_DEPARTMENT ED ON ED.EMPLOYEE_ID = E.EMPLOYEE_ID
        WHERE ED.DEPARTMENT_ID = IN_DEPT_ID;
END GET_DEPARTMENT_HEADCOUNT;
/


DECLARE
    VAR_CURSOR SYS_REFCURSOR;
    VAR_FULL_NAME VARCHAR2(100);
    VAR_SALARY EMPLOYEES.SALARY%TYPE;
BEGIN
    GET_DEPARTMENT_HEADCOUNT(IN_DEPT_ID => 1, OUT_CURSOR => VAR_CURSOR);
    -- FOR EMP IN (VAR_CURSOR) LOOP
    --     DBMS_OUTPUT.PUT_LINE('Employee name: '||EMP.FULL_NAME||CHR(10)||
    --                          'Salary: '       ||EMP.SAL||CHR(10));
    -- END LOOP;  // didn't work

    
    LOOP 
        FETCH VAR_CURSOR INTO VAR_FULL_NAME, VAR_SALARY;
        EXIT WHEN VAR_CURSOR%NOTFOUND;

        DBMS_OUTPUT.PUT_LINE('Employee name: '||VAR_FULL_NAME||CHR(10)||
                             'Salary: '       ||VAR_SALARY||CHR(10));
    END LOOP;
    CLOSE VAR_CURSOR;

    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('EXCEPTION: ' || SQLERRM);
            IF VAR_CURSOR%ISOPEN THEN CLOSE VAR_CURSOR;
            END IF;
END;
/

