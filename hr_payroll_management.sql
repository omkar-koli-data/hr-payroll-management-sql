CREATE DATABASE hr_payroll;
USE hr_payroll;
CREATE TABLE departments (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(50) UNIQUE NOT NULL,
    location VARCHAR(50)
);

CREATE TABLE employees (
    emp_id INT PRIMARY KEY,
    emp_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(15),
    hire_date DATE NOT NULL,
    dept_id INT,
    job_role VARCHAR(50),

    CONSTRAINT fk_dept FOREIGN KEY (dept_id)
    REFERENCES departments(dept_id),

    CONSTRAINT chk_role CHECK (job_role IN ('Developer','Manager','HR','Accountant','Tester'))
);

CREATE TABLE projects (
    project_id INT PRIMARY KEY,
    project_name VARCHAR(100) NOT NULL,
    start_date DATE,
    end_date DATE
);

CREATE TABLE employee_projects (
    emp_id INT,
    project_id INT,
    role VARCHAR(50),
    PRIMARY KEY (emp_id, project_id),
    FOREIGN KEY (emp_id) REFERENCES employees(emp_id),
    FOREIGN KEY (project_id) REFERENCES projects(project_id)
);

CREATE TABLE salaries (
    salary_id INT PRIMARY KEY,
    emp_id INT,
    basic_salary DECIMAL(10,2) NOT NULL,
    bonus DECIMAL(10,2) DEFAULT 0,
    deductions DECIMAL(10,2) DEFAULT 0,

    FOREIGN KEY (emp_id) REFERENCES employees(emp_id)
);

CREATE TABLE attendance (
    attendance_id INT PRIMARY KEY,
    emp_id INT,
    date DATE,
    status VARCHAR(10) CHECK (status IN ('Present','Absent','Leave')),
    FOREIGN KEY (emp_id) REFERENCES employees(emp_id)
);

INSERT INTO departments VALUES
(1, 'HR', 'Pune'),
(2, 'Development', 'Pune'),
(3, 'Finance', 'Mumbai'),
(4, 'QA', 'Pune'),
(5, 'Management', 'Mumbai');

INSERT INTO employees VALUES
(101,'Amit Sharma','amit@company.com','9876543210','2022-01-10',2,'Developer'),
(102,'Priya Singh','priya@company.com','9922334455','2021-03-15',1,'HR'),
(103,'Rahul Verma','rahul@company.com','8811223344','2020-07-22',5,'Manager'),
(104,'Neha Joshi','neha@company.com','9988776655','2023-02-10',4,'Tester'),
(105,'Karan Patel','karan@company.com','9090909090','2019-11-01',3,'Accountant'),
(106,'Sonia Mehta','sonia@company.com','8899001122','2021-04-19',2,'Developer');

INSERT INTO projects VALUES
(1,'Payroll System','2023-01-01','2023-06-30'),
(2,'E-Commerce Portal','2023-02-01','2023-09-30'),
(3,'Mobile App','2023-03-15','2023-12-31');

INSERT INTO employee_projects VALUES
(101,1,'Developer'),
(101,2,'Developer'),
(102,1,'HR Support'),
(103,2,'Manager'),
(106,3,'Developer'),
(104,2,'Tester');

INSERT INTO salaries VALUES
(1,101,60000,5000,2000),
(2,102,45000,3000,1000),
(3,103,80000,7000,5000),
(4,104,40000,2000,500),
(5,105,55000,4000,1500),
(6,106,62000,6000,2500);

INSERT INTO attendance VALUES
(1,101,'2023-12-01','Present'),
(2,102,'2023-12-01','Absent'),
(3,103,'2023-12-01','Present'),
(4,104,'2023-12-01','Leave'),
(5,105,'2023-12-01','Present'),
(6,106,'2023-12-01','Present');

-- PART A — BASIC Queries
SELECT * FROM employees;                                # Display all employees

SELECT e.emp_name, d.dept_name
FROM employees e                                        # Display employee name and department
JOIN departments d ON e.dept_id = d.dept_id;

SELECT emp_id, emp_name
FROM employees                                        # Show employees who are Developers
WHERE job_role = 'Developer';

SELECT emp_name, hire_date
FROM employees                                        # Show employees hired after 2021
WHERE hire_date > '2021-01-01';

SELECT DISTINCT job_role FROM employees;              # Show all unique job roles

-- PART B — FILTERING Queries

SELECT e.emp_name, s.basic_salary
FROM employees e
JOIN salaries s ON e.emp_id = s.emp_id              # Employees with salary > 50,000
WHERE s.basic_salary > 50000;

SELECT e.emp_name, d.location
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id       #Employees in Pune location
WHERE d.location = 'Pune';

SELECT e.emp_name
FROM employees e
JOIN employee_projects ep ON e.emp_id = ep.emp_id   # Employees who worked on Project 'Payroll System'
JOIN projects p ON ep.project_id = p.project_id
WHERE p.project_name = 'Payroll System';

SELECT e.emp_name
FROM employees e
JOIN attendance a ON e.emp_id = a.emp_id               # Employees absent on 1 Dec 2023
WHERE a.date = '2023-12-01' AND a.status = 'Absent';

SELECT emp_id, basic_salary
FROM salaries                                           # Salary < 45000
WHERE basic_salary < 45000;

-- PART C — AGGREGATE Functions

SELECT COUNT(*) AS total_employees            # Total number of employees
FROM employees;

SELECT AVG(basic_salary) AS avg_salary        # Average employee salary
FROM salaries;

SELECT MAX(basic_salary) AS max_salary        # Highest salary
FROM salaries;

SELECT MIN(basic_salary) AS min_salary        # Minimum salary
FROM salaries;

SELECT SUM(bonus) AS total_bonus             # Total bonus paid
FROM salaries;

-- PART D — GROUP BY Queries

SELECT d.dept_name, COUNT(e.emp_id) AS total_employees
FROM departments d
LEFT JOIN employees e ON d.dept_id = e.dept_id              # Department-wise employee count
GROUP BY d.dept_name;

SELECT d.dept_name, AVG(s.basic_salary) AS avg_salary
FROM employees e
JOIN salaries s ON e.emp_id = s.emp_id                   # Department-wise average salary
JOIN departments d ON e.dept_id = d.dept_id
GROUP BY d.dept_name;

SELECT job_role, COUNT(*) AS total
FROM employees                                           # Count employees role-wise
GROUP BY job_role;

SELECT p.project_name, COUNT(ep.emp_id) AS employee_count
FROM projects p                                                     # Project-wise employee count
LEFT JOIN employee_projects ep ON p.project_id = ep.project_id
GROUP BY p.project_name;

SELECT status, COUNT(*) AS total
FROM attendance                               # Status wise attendance count
GROUP BY status; 

-- PART F — SUBQUERIES

SELECT emp_name
FROM employees
WHERE emp_id IN (                                                  # Employees earning more than average salary
    SELECT emp_id FROM salaries
    WHERE basic_salary > (SELECT AVG(basic_salary) FROM salaries)
);

SELECT emp_name
FROM employees
WHERE emp_id = (                              # Employee with highest salary
    SELECT emp_id FROM salaries
    ORDER BY basic_salary DESC LIMIT 1
);

SELECT emp_name
FROM employees                                                # Employees NOT assigned to any project
WHERE emp_id NOT IN (SELECT emp_id FROM employee_projects);

SELECT emp_name
FROM employees                                             # Employees from Finance department
WHERE dept_id = (SELECT dept_id FROM departments WHERE dept_name='Finance');

SELECT e.emp_name                                     # Employees with salary higher than Manager’s average
FROM employees e
JOIN salaries s ON e.emp_id = s.emp_id
WHERE s.basic_salary >
(
    SELECT AVG(s2.basic_salary)
    FROM employees e2
    JOIN salaries s2 ON e2.emp_id = s2.emp_id
    WHERE e2.job_role = 'Manager'
);

-- PART F — JOINS

SELECT e.emp_name, d.dept_name, s.basic_salary       # Employee details with salary
FROM employees e
JOIN salaries s ON e.emp_id = s.emp_id
JOIN departments d ON e.dept_id = d.dept_id;

SELECT e.emp_name, p.project_name                  # Employee project list
FROM employees e
JOIN employee_projects ep ON e.emp_id = ep.emp_id
JOIN projects p ON ep.project_id = p.project_id;

SELECT e.emp_name, a.date, a.status                # Employees with attendance
FROM employees e
JOIN attendance a ON e.emp_id = a.emp_id;

SELECT dept_name                               # Department with no employees
FROM departments
WHERE dept_id NOT IN (SELECT dept_id FROM employees);

SELECT e.emp_name,                                              # Employees with salary + bonus – deduction
(s.basic_salary + s.bonus - s.deductions) AS net_salary
FROM employees e
JOIN salaries s ON e.emp_id = s.emp_id;

-- PART G — ADVANCED (Window Functions)

SELECT emp_id, basic_salary,                                # Salary ranking
RANK() OVER (ORDER BY basic_salary DESC) AS salary_rank
FROM salaries;

SELECT e.emp_name, d.dept_name, s.basic_salary,            # Department-wise salary ranking
DENSE_RANK() OVER (PARTITION BY d.dept_name ORDER BY s.basic_salary DESC) AS dept_rank
FROM employees e
JOIN salaries s ON e.emp_id = s.emp_id
JOIN departments d ON e.dept_id = d.dept_id;

SELECT emp_id, basic_salary,                           # Cumulative salary
SUM(basic_salary) OVER (ORDER BY basic_salary) AS cumulative
FROM salaries;

SELECT emp_id, date,                                        # Monthly attendance count (window)
COUNT(*) OVER (PARTITION BY emp_id) AS total_days_recorded
FROM attendance;

-- Views 
CREATE VIEW high_earners AS
SELECT emp_id, basic_salary
FROM salaries
WHERE basic_salary > 60000;

CREATE VIEW dept_salary_summary AS
SELECT d.dept_name, AVG(s.basic_salary) AS avg_salary
FROM employees e
JOIN salaries s ON e.emp_id = s.emp_id
JOIN departments d ON d.dept_id = e.dept_id
GROUP BY d.dept_name;

CREATE VIEW employee_project_view AS
SELECT e.emp_name, p.project_name, ep.role
FROM employees e
JOIN employee_projects ep ON e.emp_id = ep.emp_id
JOIN projects p ON p.project_id = ep.project_id;

-- DML Operations

UPDATE salaries SET basic_salary = basic_salary + 5000   # Update salary
WHERE emp_id = 101;

DELETE FROM attendance WHERE status = 'Absent';   # Delete all "Absent"

INSERT INTO projects VALUES
(4, 'AI Chatbot', '2024-01-01', '2024-09-30');  # Insert new project

UPDATE employees SET dept_id = 3        # Transfer employee
WHERE emp_id = 106;

-- Constraints & Index

CREATE INDEX idx_email ON employees(email);     # Create Index

ALTER TABLE salaries
ADD CONSTRAINT chk_min_salary CHECK (basic_salary >= 30000); # Add CHECK

ALTER TABLE employees
MODIFY phone VARCHAR(15) NOT NULL;   # Add NOT NULL
