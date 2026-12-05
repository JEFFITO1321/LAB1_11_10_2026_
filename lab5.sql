
SET SERVEROUTPUT ON;

-- Zadanie 1

DECLARE
    numer_max NUMBER;
    nazwa_departamentu departments.department_name%TYPE := 'EDUCATION';
BEGIN
    SELECT MAX(department_id)
    INTO numer_max
    FROM departments;

    numer_max := numer_max + 10;

    INSERT INTO departments (
        department_id, department_name, manager_id, location_id
    )
    VALUES (
        numer_max, nazwa_departamentu, NULL, NULL
    );

    DBMS_OUTPUT.PUT_LINE('Dodano departament EDUCATION');
    DBMS_OUTPUT.PUT_LINE('Numer departamentu: ' || numer_max);
END;
/

-- Zadanie 2

BEGIN
    UPDATE departments
    SET location_id = 3000
    WHERE department_name = 'EDUCATION';

    DBMS_OUTPUT.PUT_LINE('Zmieniono location_id na 3000');
END;
/

-- Zadanie 3

CREATE TABLE MOJE_LICZBY (
    liczba VARCHAR2(10)
);

BEGIN
    FOR i IN 1..10 LOOP
        IF i <> 4 AND i <> 6 THEN
            INSERT INTO MOJE_LICZBY
            VALUES (TO_CHAR(i));
        END IF;
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('Wstawiono liczby do tabeli');
END;
/

-- Zadanie 4

DECLARE
    v_kraj countries.country_name%TYPE;
    v_region countries.region_id%TYPE;
BEGIN
    SELECT country_name, region_id
    INTO v_kraj, v_region
    FROM countries
    WHERE country_id = 'CA';

    DBMS_OUTPUT.PUT_LINE('Nazwa kraju: ' || v_kraj);
    DBMS_OUTPUT.PUT_LINE('Region ID: ' || v_region);
END;
/

-- Zadanie 5

DECLARE
    v_job jobs%ROWTYPE;

    CURSOR c_jobs IS
        SELECT *
        FROM jobs
        WHERE job_title LIKE '%Manager%';

    liczba_zmienionych NUMBER := 0;
BEGIN
    OPEN c_jobs;

    LOOP
        FETCH c_jobs INTO v_job;
        EXIT WHEN c_jobs%NOTFOUND;

        UPDATE jobs
        SET min_salary = min_salary * 1.05
        WHERE job_id = v_job.job_id;

        liczba_zmienionych := liczba_zmienionych + SQL%ROWCOUNT;
    END LOOP;

    CLOSE c_jobs;

    DBMS_OUTPUT.PUT_LINE(
        'Liczba zaktualizowanych rekordow: ' || liczba_zmienionych
    );

    ROLLBACK;
END;
/

-- Zadanie 6

DECLARE
    v_job jobs%ROWTYPE;
BEGIN
    SELECT *
    INTO v_job
    FROM jobs
    WHERE max_salary = (
        SELECT MAX(max_salary)
        FROM jobs
    )
    AND ROWNUM = 1;

    DBMS_OUTPUT.PUT_LINE('Stanowisko: ' || v_job.job_title);
    DBMS_OUTPUT.PUT_LINE('ID stanowiska: ' || v_job.job_id);
    DBMS_OUTPUT.PUT_LINE('Maksymalna pensja: ' || v_job.max_salary);
END;
/

-- Zadanie 7

DECLARE
    CURSOR c_kraje(p_region_id NUMBER) IS
        SELECT
            c.country_name,
            COUNT(e.employee_id) AS liczba_pracownikow
        FROM countries c
        LEFT JOIN locations l
            ON c.country_id = l.country_id
        LEFT JOIN departments d
            ON l.location_id = d.location_id
        LEFT JOIN employees e
            ON d.department_id = e.department_id
        WHERE c.region_id = p_region_id
        GROUP BY c.country_name;

    v_kraj countries.country_name%TYPE;
    v_liczba NUMBER;
BEGIN
    OPEN c_kraje(1);

    LOOP
        FETCH c_kraje INTO v_kraj, v_liczba;
        EXIT WHEN c_kraje%NOTFOUND;

        DBMS_OUTPUT.PUT_LINE(
            v_kraj || ' - pracownicy: ' || v_liczba
        );
    END LOOP;

    CLOSE c_kraje;
END;
/

-- Zadanie 8

DECLARE
    CURSOR c_pracownicy IS
        SELECT last_name, salary
        FROM employees
        WHERE department_id = 50;

    v_nazwisko employees.last_name%TYPE;
    v_pensja employees.salary%TYPE;
BEGIN
    OPEN c_pracownicy;

    LOOP
        FETCH c_pracownicy INTO v_nazwisko, v_pensja;
        EXIT WHEN c_pracownicy%NOTFOUND;

        IF v_pensja > 3100 THEN
            DBMS_OUTPUT.PUT_LINE(
                v_nazwisko || ' - nie dawac podwyzki'
            );
        ELSE
            DBMS_OUTPUT.PUT_LINE(
                v_nazwisko || ' - dac podwyzke'
            );
        END IF;
    END LOOP;

    CLOSE c_pracownicy;
END;
/

-- Zadanie 9

DECLARE
    CURSOR c_pracownicy(
        p_min NUMBER,
        p_max NUMBER,
        p_litera CHAR
    ) IS
        SELECT first_name, last_name
        FROM employees
        WHERE salary BETWEEN p_min AND p_max
        AND UPPER(SUBSTR(first_name, 1, 1)) = UPPER(p_litera);

    v_imie employees.first_name%TYPE;
    v_nazwisko employees.last_name%TYPE;
BEGIN
    DBMS_OUTPUT.PUT_LINE('Pensje 1000-5000, imie na A:');

    OPEN c_pracownicy(1000, 5000, 'A');

    LOOP
        FETCH c_pracownicy INTO v_imie, v_nazwisko;
        EXIT WHEN c_pracownicy%NOTFOUND;

        DBMS_OUTPUT.PUT_LINE(v_imie || ' ' || v_nazwisko);
    END LOOP;

    CLOSE c_pracownicy;

    DBMS_OUTPUT.PUT_LINE('Pensje 5000-20000, imie na U:');

    OPEN c_pracownicy(5000, 20000, 'U');

    LOOP
        FETCH c_pracownicy INTO v_imie, v_nazwisko;
        EXIT WHEN c_pracownicy%NOTFOUND;

        DBMS_OUTPUT.PUT_LINE(v_imie || ' ' || v_nazwisko);
    END LOOP;

    CLOSE c_pracownicy;
END;
/

-- Zadanie 10

CREATE TABLE STATYSTYKI_MENEDZEROW (
    manager_id NUMBER,
    liczba_podwladnych NUMBER,
    roznica_pensji NUMBER
);

DECLARE
    v_liczba NUMBER;
    v_roznica NUMBER;
BEGIN
    FOR m IN (
        SELECT DISTINCT manager_id
        FROM employees
        WHERE manager_id IS NOT NULL
    )
    LOOP
        SELECT
            COUNT(*),
            NVL(MAX(salary) - MIN(salary), 0)
        INTO
            v_liczba,
            v_roznica
        FROM employees
        WHERE manager_id = m.manager_id;

        INSERT INTO STATYSTYKI_MENEDZEROW (
            manager_id,
            liczba_podwladnych,
            roznica_pensji
        )
        VALUES (
            m.manager_id,
            v_liczba,
            v_roznica
        );
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('Zapisano statystyki menedzerow');

    COMMIT;
END;
/

SELECT *
FROM STATYSTYKI_MENEDZEROW
ORDER BY manager_id;

SELECT *
FROM MOJE_LICZBY;
