
-- Zadanie 1

DECLARE
    v_id DEPARTAMENS.DEPARTAMENT_ID%TYPE;
    v_name DEPARTAMENS.DEPARTAMENT_NAME%TYPE;
BEGIN
    v_name := 'EDUCATION';

    SELECT NVL(MAX(DEPARTAMENT_ID), 0) + 10
    INTO v_id
    FROM DEPARTAMENS;

    INSERT INTO DEPARTAMENS
        (DEPARTAMENT_ID, DEPARTAMENT_NAME)
    VALUES
        (v_id, v_name);

    DBMS_OUTPUT.PUT_LINE('Dodano dział EDUCATION, ID: ' || v_id);
END;
/

-- Zadanie 2

UPDATE DEPARTAMENS
SET LOCATION_ID = 3000
WHERE DEPARTAMENT_NAME = 'EDUCATION';

COMMIT;

-- Zadanie 3

DELETE FROM MOJE_LICZBY;

BEGIN
    FOR i IN 1..10 LOOP
        IF i NOT IN (4, 6) THEN
            INSERT INTO MOJE_LICZBY VALUES (i);
        END IF;
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('Dodano liczby od 1 do 10 bez 4 i 6.');
END;
/

-- Zadanie 4

SELECT *
FROM COUNTRY
WHERE COUNTRY_ID = 'CA';

-- Zadanie 5

DECLARE
    CURSOR c_jobs IS
        SELECT JOB_ID, MIN_SALARY
        FROM JOBS
        WHERE JOB_TITLE LIKE '%Manager%'
        FOR UPDATE;

    v_count NUMBER := 0;
BEGIN
    FOR r IN c_jobs LOOP
        UPDATE JOBS
        SET MIN_SALARY = MIN_SALARY * 1.05
        WHERE CURRENT OF c_jobs;

        v_count := v_count + 1;
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('Zaktualizowano rekordów: ' || v_count);

    ROLLBACK;
END;
/

-- Zadanie 6

DECLARE
    v_title JOBS.JOB_TITLE%TYPE;
    v_id JOBS.JOB_ID%TYPE;
    v_salary JOBS.MAX_SALARY%TYPE;
BEGIN
    SELECT JOB_TITLE, JOB_ID, MAX_SALARY
    INTO v_title, v_id, v_salary
    FROM JOBS
    WHERE MAX_SALARY = (SELECT MAX(MAX_SALARY) FROM JOBS);

    DBMS_OUTPUT.PUT_LINE('Stanowisko: ' || v_title);
    DBMS_OUTPUT.PUT_LINE('ID: ' || v_id);
    DBMS_OUTPUT.PUT_LINE('Maksymalna pensja: ' || v_salary);
END;
/

-- Zadanie 7

DECLARE
    CURSOR c_country(p_region_id NUMBER) IS
        SELECT c.COUNTRY_NAME,
               COUNT(e.EMPLYEE_ID) AS LICZBA_PRACOWNIKOW
        FROM COUNTRY c
        JOIN LOCATIONS l
            ON c.COUNTRY_ID = l.COUNTRY_ID
        JOIN DEPARTAMENS d
            ON l.LOCATIONS_ID = d.LOCATION_ID
        JOIN EMPLOYEES e
            ON d.DEPARTAMENT_ID = e.DEPARTAMENT_ID
        WHERE c.REGION_ID = p_region_id
        GROUP BY c.COUNTRY_NAME;
BEGIN
    FOR r IN c_country(1) LOOP
        DBMS_OUTPUT.PUT_LINE(
            r.COUNTRY_NAME || ': ' || r.LICZBA_PRACOWNIKOW
        );
    END LOOP;
END;
/

-- Zadanie 8

DECLARE
    CURSOR c_emp IS
        SELECT FIRST_NAME, LAST_NAME, SALARY
        FROM EMPLOYEES
        WHERE DEPARTAMENT_ID = 50;
BEGIN
    FOR r IN c_emp LOOP
        IF r.SALARY > 3100 THEN
            DBMS_OUTPUT.PUT_LINE(
                r.FIRST_NAME || ' ' || r.LAST_NAME ||
                ' zarabia więcej niż 3100'
            );
        ELSE
            DBMS_OUTPUT.PUT_LINE(
                r.FIRST_NAME || ' ' || r.LAST_NAME ||
                ' zarabia nie więcej niż 3100'
            );
        END IF;
    END LOOP;
END;
/

-- Zadanie 9

DECLARE
    CURSOR c_emp(p_min NUMBER, p_max NUMBER, p_letter CHAR) IS
        SELECT FIRST_NAME, LAST_NAME, SALARY
        FROM EMPLOYEES
        WHERE SALARY BETWEEN p_min AND p_max
          AND UPPER(SUBSTR(FIRST_NAME, 1, 1)) = UPPER(p_letter);
BEGIN
    DBMS_OUTPUT.PUT_LINE('Pensja 1000-5000, imię na A:');

    FOR r IN c_emp(1000, 5000, 'A') LOOP
        DBMS_OUTPUT.PUT_LINE(
            r.FIRST_NAME || ' ' || r.LAST_NAME || ': ' || r.SALARY
        );
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('Pensja 5000-20000, imię na U:');

    FOR r IN c_emp(5000, 20000, 'U') LOOP
        DBMS_OUTPUT.PUT_LINE(
            r.FIRST_NAME || ' ' || r.LAST_NAME || ': ' || r.SALARY
        );
    END LOOP;
END;
/

-- Zadanie 10

DELETE FROM STATYSTYKI_MENEDZEROW;

DECLARE
    CURSOR c_manager IS
        SELECT DISTINCT MANAGER_ID
        FROM EMPLOYEES
        WHERE MANAGER_ID IS NOT NULL;

    v_count NUMBER;
    v_min NUMBER;
    v_max NUMBER;
BEGIN
    FOR r IN c_manager LOOP
        SELECT COUNT(*), MIN(SALARY), MAX(SALARY)
        INTO v_count, v_min, v_max
        FROM EMPLOYEES
        WHERE MANAGER_ID = r.MANAGER_ID;

        INSERT INTO STATYSTYKI_MENEDZEROW
            (MANAGER_ID, LICZBA_PODWLADNYCH, ROZNICA_PENSJI)
        VALUES
            (r.MANAGER_ID, v_count, v_max - v_min);
    END LOOP;

    COMMIT;

    DBMS_OUTPUT.PUT_LINE('Zapisano statystyki menedżerów.');
END;
/

-- Wyświetlenie wyników

SELECT * FROM STATYSTYKI_MENEDZEROW;

SELECT * FROM MOJE_LICZBY ORDER BY 1;

