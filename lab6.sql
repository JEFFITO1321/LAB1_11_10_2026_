
-- ZADANIE 1
CREATE OR REPLACE PROCEDURE dodaj_job (
    p_job_id IN jobs.job_id%TYPE,
    p_job_title IN jobs.job_title%TYPE
)
AS
BEGIN
    INSERT INTO jobs (job_id, job_title)
    VALUES (p_job_id, p_job_title);

    DBMS_OUTPUT.PUT_LINE('Dodano stanowisko.');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Blad dodawania stanowiska: ' || SQLERRM);
END;
/

-- ZADANIE 2
CREATE OR REPLACE PROCEDURE modyfikuj_job (
    p_job_id IN jobs.job_id%TYPE,
    p_job_title IN jobs.job_title%TYPE
)
AS
BEGIN
    UPDATE jobs
    SET job_title = p_job_title
    WHERE job_id = p_job_id;

    IF SQL%ROWCOUNT = 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Nie znaleziono stanowiska.');
    END IF;

    DBMS_OUTPUT.PUT_LINE('Zmieniono stanowisko.');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Blad modyfikacji: ' || SQLERRM);
END;
/

-- ZADANIE 3
CREATE OR REPLACE PROCEDURE usun_job (
    p_job_id IN jobs.job_id%TYPE
)
AS
BEGIN
    DELETE FROM jobs
    WHERE job_id = p_job_id;

    IF SQL%ROWCOUNT = 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'Nie znaleziono stanowiska do usuniecia.');
    END IF;

    DBMS_OUTPUT.PUT_LINE('Usunieto stanowisko.');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Blad usuwania: ' || SQLERRM);
END;
/

-- ZADANIE 4
CREATE OR REPLACE PROCEDURE pobierz_pracownika (
    p_id IN employees.emplyee_id%TYPE,
    p_nazwisko OUT employees.last_name%TYPE,
    p_zarobki OUT employees.salary%TYPE
)
AS
BEGIN
    SELECT last_name, salary
    INTO p_nazwisko, p_zarobki
    FROM employees
    WHERE emplyee_id = p_id;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Nie znaleziono pracownika.');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Blad: ' || SQLERRM);
END;
/

-- ZADANIE 5
CREATE OR REPLACE PROCEDURE dodaj_pracownika (
    p_id IN employees.emplyee_id%TYPE,
    p_imie IN employees.first_name%TYPE,
    p_nazwisko IN employees.last_name%TYPE,
    p_email IN employees.email%TYPE,
    p_data_zatrudnienia IN employees.hire_date%TYPE,
    p_job_id IN employees.job_id%TYPE,
    p_zarobki IN employees.salary%TYPE DEFAULT 1000,
    p_department_id IN employees.departament_id%TYPE DEFAULT 50
)
AS
BEGIN
    IF p_zarobki > 20000 THEN
        RAISE_APPLICATION_ERROR(-20003, 'Wynagrodzenie nie moze przekraczac 20000.');
    END IF;

    INSERT INTO employees (
        emplyee_id,
        first_name,
        last_name,
        email,
        hire_date,
        job_id,
        salary,
        departament_id
    )
    VALUES (
        p_id,
        p_imie,
        p_nazwisko,
        p_email,
        p_data_zatrudnienia,
        p_job_id,
        p_zarobki,
        p_department_id
    );

    DBMS_OUTPUT.PUT_LINE('Dodano pracownika.');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Blad dodawania pracownika: ' || SQLERRM);
END;
/

-- ZADANIE 6
CREATE OR REPLACE PROCEDURE srednia_zarobkow (
    p_manager_id IN employees.manager_id%TYPE,
    p_srednia OUT NUMBER
)
AS
BEGIN
    SELECT AVG(salary)
    INTO p_srednia
    FROM employees
    WHERE manager_id = p_manager_id;

    DBMS_OUTPUT.PUT_LINE('Srednia zarobkow: ' || p_srednia);
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Blad: ' || SQLERRM);
END;
/

-- ZADANIE 7
CREATE OR REPLACE PROCEDURE podwyzka_departamentu (
    p_department_id IN departamens.departament_id%TYPE,
    p_procent IN NUMBER
)
AS
BEGIN
    UPDATE employees e
    SET salary = salary * (1 + p_procent / 100)
    WHERE departament_id = p_department_id
    AND salary * (1 + p_procent / 100) BETWEEN
        (SELECT min_salary FROM jobs WHERE job_id = e.job_id)
        AND
        (SELECT max_salary FROM jobs WHERE job_id = e.job_id);

    IF SQL%ROWCOUNT = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Nie zmieniono wynagrodzen.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('Zmieniono wynagrodzenia: ' || SQL%ROWCOUNT);
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Blad: ' || SQLERRM);
END;
/

-- ZADANIE 8
CREATE OR REPLACE PROCEDURE przenies_pracownika (
    p_employee_id IN employees.emplyee_id%TYPE,
    p_new_department_id IN departamens.departament_id%TYPE
)
AS
    v_liczba NUMBER;
BEGIN
    SELECT COUNT(*)
    INTO v_liczba
    FROM employees
    WHERE emplyee_id = p_employee_id;

    IF v_liczba = 0 THEN
        RAISE_APPLICATION_ERROR(-20004, 'Pracownik nie istnieje.');
    END IF;

    SELECT COUNT(*)
    INTO v_liczba
    FROM departamens
    WHERE departament_id = p_new_department_id;

    IF v_liczba = 0 THEN
        RAISE_APPLICATION_ERROR(-20005, 'Nowy departament nie istnieje.');
    END IF;

    UPDATE employees
    SET departament_id = p_new_department_id
    WHERE emplyee_id = p_employee_id;

    DBMS_OUTPUT.PUT_LINE('Przeniesiono pracownika.');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Blad przenoszenia: ' || SQLERRM);
END;
/

-- ZADANIE 9
CREATE OR REPLACE PROCEDURE usun_departament (
    p_department_id IN departamens.departament_id%TYPE
)
AS
    v_liczba NUMBER;
BEGIN
    SELECT COUNT(*)
    INTO v_liczba
    FROM employees
    WHERE departament_id = p_department_id;

    IF v_liczba > 0 THEN
        RAISE_APPLICATION_ERROR(
            -20006,
            'Nie mozna usunac departamentu, poniewaz ma przypisanych pracownikow.'
        );
    END IF;

    DELETE FROM departamens
    WHERE departament_id = p_department_id;

    IF SQL%ROWCOUNT = 0 THEN
        RAISE_APPLICATION_ERROR(-20007, 'Departament nie istnieje.');
    END IF;

    DBMS_OUTPUT.PUT_LINE('Usunieto departament.');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Blad usuwania departamentu: ' || SQLERRM);
END;
/
