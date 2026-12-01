-- =============================================
-- 1. TO START (Database, Schema, Sequence & Table)
-- =============================================

CREATE DATABASE CompanyDB;
GO

USE CompanyDB;
GO

CREATE SCHEMA Sales;
GO

CREATE SEQUENCE Sales.EmployeeSeq
    AS INT
    START WITH 1
    INCREMENT BY 1;
GO

CREATE TABLE Sales.employees (
    employee_id INT NOT NULL DEFAULT (NEXT VALUE FOR Sales.EmployeeSeq) PRIMARY KEY,
    first_name  VARCHAR(50) NOT NULL,
    last_name   VARCHAR(50) NOT NULL,
    salary      DECIMAL(10, 2)
);
GO

ALTER TABLE Sales.employees
ADD hire_date DATE NULL;
GO

-- Insert mock data (Replace with your Mockaroo INSERT script)
INSERT INTO Sales.employees (
    first_name,
    last_name,
    salary,
    hire_date
)
VALUES
    ('John', 'Smith', 55000.00, '2020-05-15'),
    ('Jane', 'Doe', 48000.00, '2021-03-10'),
    ('Michael', 'Scott', 62000.00, '2020-11-01');
GO


-- =============================================
-- 2. DATA MANIPULATION EXERCISES
-- =============================================

-- Select all columns
SELECT
    *
FROM
    Sales.employees;

-- Retrieve first_name and last_name
SELECT
    first_name,
    last_name
FROM
    Sales.employees;

-- Retrieve full name as one column
SELECT
    first_name + ' ' + last_name AS full_name
FROM
    Sales.employees;

-- Average salary of all employees
SELECT
    AVG(salary) AS average_salary
FROM
    Sales.employees;

-- Salary greater than 50000
SELECT
    *
FROM
    Sales.employees
WHERE
    salary > 50000;

-- Hired in the year 2020
SELECT
    *
FROM
    Sales.employees
WHERE
    YEAR(hire_date) = 2020;

-- Last names start with 'S'
SELECT
    *
FROM
    Sales.employees
WHERE
    last_name LIKE 'S%';

-- Top 10 highest-paid employees
SELECT TOP 10
    *
FROM
    Sales.employees
ORDER BY
    salary DESC;

-- Salaries between 40000 and 60000
SELECT
    *
FROM
    Sales.employees
WHERE
    salary BETWEEN 40000 AND 60000;

-- Names containing 'man'
SELECT
    *
FROM
    Sales.employees
WHERE
    first_name LIKE '%man%'
    OR last_name LIKE '%man%';

-- NULL value in hire_date
SELECT
    *
FROM
    Sales.employees
WHERE
    hire_date IS NULL;

-- Salary in (40000, 45000, 50000)
SELECT
    *
FROM
    Sales.employees
WHERE
    salary IN (40000, 45000, 50000);

-- Hired between '2020-01-01' and '2021-01-01'
SELECT
    *
FROM
    Sales.employees
WHERE
    hire_date BETWEEN '2020-01-01' AND '2021-01-01';

-- Salaries in descending order
SELECT
    *
FROM
    Sales.employees
ORDER BY
    salary DESC;

-- First 5 employees ordered by last_name ascending
SELECT TOP 5
    *
FROM
    Sales.employees
ORDER BY
    last_name ASC;

-- Salary > 55000 and hired in 2020
SELECT
    *
FROM
    Sales.employees
WHERE
    salary > 55000
    AND YEAR(hire_date) = 2020;

-- First name is 'John' or 'Jane'
SELECT
    *
FROM
    Sales.employees
WHERE
    first_name IN ('John', 'Jane');

-- Salary <= 55000 and hire_date after '2022-01-01'
SELECT
    *
FROM
    Sales.employees
WHERE
    salary <= 55000
    AND hire_date > '2022-01-01';

-- Salary greater than the average salary
SELECT
    *
FROM
    Sales.employees
WHERE
    salary > (
        SELECT AVG(salary)
        FROM Sales.employees
    );

-- 3rd to 7th highest-paid employees
SELECT
    *
FROM
    Sales.employees
ORDER BY
    salary DESC
OFFSET 2 ROWS FETCH NEXT 5 ROWS ONLY;

-- Hired after '2021-01-01' in alphabetical order
SELECT
    *
FROM
    Sales.employees
WHERE
    hire_date > '2021-01-01'
ORDER BY
    first_name ASC,
    last_name ASC;

-- Salary > 50000 and last name not starting with 'A'
SELECT
    *
FROM
    Sales.employees
WHERE
    salary > 50000
    AND last_name NOT LIKE 'A%';

-- Salary is not NULL
SELECT
    *
FROM
    Sales.employees
WHERE
    salary IS NOT NULL;

-- Names containing 'e' or 'i' and salary > 45000
SELECT
    *
FROM
    Sales.employees
WHERE
    (first_name LIKE '%e%' OR first_name LIKE '%i%'
     OR last_name LIKE '%e%' OR last_name LIKE '%i%')
    AND salary > 45000;
GO


-- =============================================
-- 3. JOIN-RELATED EXERCISES
-- =============================================

CREATE TABLE Sales.departments (
    department_id   INT PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL,
    manager_id      INT NULL,
    CONSTRAINT FK_Departments_Manager FOREIGN KEY (manager_id)
        REFERENCES Sales.employees(employee_id)
);
GO

ALTER TABLE Sales.employees
ADD department_id INT NULL;
GO

ALTER TABLE Sales.employees
ADD CONSTRAINT FK_Employees_Department FOREIGN KEY (department_id)
    REFERENCES Sales.departments(department_id);
GO

-- Employees with their department names (INNER JOIN)
SELECT
    e.*,
    d.department_name
FROM
    Sales.employees e
INNER JOIN
    Sales.departments d ON e.department_id = d.department_id;

-- Employees who don't belong to any department (LEFT JOIN)
SELECT
    e.*
FROM
    Sales.employees e
LEFT JOIN
    Sales.departments d ON e.department_id = d.department_id
WHERE
    d.department_id IS NULL;

-- All departments and their employee count
SELECT
    d.department_id,
    d.department_name,
    COUNT(e.employee_id) AS employee_count
FROM
    Sales.departments d
LEFT JOIN
    Sales.employees e ON d.department_id = e.department_id
GROUP BY
    d.department_id,
    d.department_name;

-- Highest-paid employee in each department
SELECT
    d.department_name,
    e.employee_id,
    e.first_name,
    e.last_name,
    e.salary
FROM
    Sales.departments d
INNER JOIN
    Sales.employees e ON d.department_id = e.department_id
WHERE
    e.salary = (
        SELECT MAX(e2.salary)
        FROM Sales.employees e2
        WHERE e2.department_id = d.department_id
    );
GO


-- =============================================
-- 4. STORED PROCEDURES & TRIGGER
-- =============================================

-- Part 1: Employees Table & Stored Procedures
CREATE TABLE Employees (
    Id        INT IDENTITY(1, 1) PRIMARY KEY,
    FirstName VARCHAR(50) NOT NULL,
    LastName  VARCHAR(50) NOT NULL,
    Salary    DECIMAL(10, 2) NOT NULL
);
GO

CREATE PROCEDURE GetAllEmployees
AS
BEGIN
    SELECT
        Id,
        FirstName,
        LastName,
        Salary
    FROM
        Employees;
END;
GO

CREATE PROCEDURE GetHighSalaryEmployees
    @MinSalary DECIMAL(10, 2)
AS
BEGIN
    SELECT
        Id,
        FirstName,
        LastName,
        Salary
    FROM
        Employees
    WHERE
        Salary > @MinSalary;
END;
GO

CREATE PROCEDURE AddEmployee
    @FirstName VARCHAR(50),
    @LastName  VARCHAR(50),
    @Salary    DECIMAL(10, 2)
AS
BEGIN
    INSERT INTO Employees (
        FirstName,
        LastName,
        Salary
    )
    VALUES (
        @FirstName,
        @LastName,
        @Salary
    );
END;
GO

-- Part 2: EmployeeLog Table & AFTER INSERT Trigger
CREATE TABLE EmployeeLog (
    Id         INT IDENTITY(1, 1) PRIMARY KEY,
    EmployeeId INT NOT NULL,
    Action     VARCHAR(50) NOT NULL,
    ActionDate DATETIME NOT NULL DEFAULT GETDATE()
);
GO

CREATE TRIGGER trg_AfterInsert_Employees
ON Employees
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO EmployeeLog (
        EmployeeId,
        Action,
        ActionDate
    )
    SELECT
        i.Id,
        'INSERT',
        GETDATE()
    FROM
        inserted i;
END;
GO

-- Test Stored Procedure & Trigger
EXEC AddEmployee 'Ahmed', 'Ali', 60000;
SELECT * FROM Employees;
SELECT * FROM EmployeeLog;
GO


-- =============================================
-- 5. SEARCH TASK
-- =============================================

/*
1- DELETE vs TRUNCATE:
- DELETE: DML command, removes specific rows with WHERE or all rows one by one, logs each row deletion, fires DELETE triggers, and does NOT reset IDENTITY.
- TRUNCATE: DDL command, removes all rows quickly by deallocating data pages, logs minimal info, resets IDENTITY to seed, does NOT fire triggers, and cannot be used if referenced by a Foreign Key.

2- Transaction Log Backup:
- A backup of all transaction log records since the last Transaction Log Backup (or Full Backup). Used in Full/Bulk-Logged recovery models to allow Point-in-Time recovery and free up inactive space in the log file.

3- What is a Database Job:
- An automated task or sequence of steps managed by SQL Server Agent that runs on a schedule, on demand, or in response to an alert (e.g., automated backups, index maintenance, running scripts).
*/