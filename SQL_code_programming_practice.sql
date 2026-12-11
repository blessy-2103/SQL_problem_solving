-- ====================================================================================
--  SQL PRACTICE BOOK: 250 SOLVED QUERIES
-- ====================================================================================
--  HOW TO USE
--    1. Run the SETUP section once. It creates 12 tables and fills them with sample data.
--    2. Each question below has a number, a difficulty tag and a solution query.
--       Cover the solution, try the question yourself, then compare.
--    3. The file can be re-run from the top at any time (the setup drops and rebuilds tables).
--
--  TESTED ON : every one of the 250 solutions was executed without errors against the
--              sample data below in DuckDB, using standard SQL.
--  TARGET    : written for MySQL 8.0+ style SQL (also works in PostgreSQL for most queries).
--  NOTES     : INTERSECT / EXCEPT need MySQL 8.0.31 or later. MySQL has no FULL OUTER JOIN,
--              so that question uses LEFT JOIN + UNION + RIGHT JOIN. A few date and string
--              functions differ between databases; if one fails, check your database's syntax.
--
--  DIFFICULTY : [Easy]  [Medium]  [Hard]
--
--  CONTENTS
--    Q  1 - Q24   Basic retrieval and filtering  (24 questions)
--    Q 25 - Q55   Aggregate functions, GROUP BY and HAVING  (31 questions)
--    Q 56 - Q90   Joins  (35 questions)
--    Q 91 - Q119  Subqueries  (29 questions)
--    Q120 - Q149  Window functions  (30 questions)
--    Q150 - Q164  CTEs and recursive queries  (15 questions)
--    Q165 - Q193  String, date and numeric functions, CASE  (29 questions)
--    Q194 - Q207  Set operations, duplicates and data quality  (14 questions)
--    Q208 - Q234  Interview classics  (27 questions)
--    Q235 - Q250  DDL, DML, views, indexes and transactions  (16 questions)
--
--  TABLES (sample company + online shop + college data)
--    departments(dept_id, dept_name, location)
--    employees(emp_id, first_name, last_name, email, hire_date, job_title, salary, commission, manager_id, dept_id)
--    projects(project_id, project_name, dept_id, start_date, budget)
--    assignments(emp_id, project_id, hours)
--    customers(customer_id, customer_name, city, country, signup_date)
--    products(product_id, product_name, category, price, stock)
--    orders(order_id, customer_id, order_date, status)
--    order_items(order_id, product_id, quantity, discount)   -- discount is a percentage
--    students(student_id, student_name, dept, city)
--    marks(student_id, subject, score)
--    daily_sales(sale_date, amount)
--    login_activity(user_id, login_date)
-- ====================================================================================

-- ====================================================================================
--  SETUP: CREATE TABLES AND LOAD SAMPLE DATA
-- ====================================================================================
DROP VIEW IF EXISTS dept_summary;
DROP TABLE IF EXISTS feedback;
DROP TABLE IF EXISTS emp_backup;
DROP TABLE IF EXISTS marks;
DROP TABLE IF EXISTS students;
DROP TABLE IF EXISTS login_activity;
DROP TABLE IF EXISTS daily_sales;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS assignments;
DROP TABLE IF EXISTS projects;
DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS departments;

CREATE TABLE departments (
    dept_id    INT PRIMARY KEY,
    dept_name  VARCHAR(50) NOT NULL,
    location   VARCHAR(50)
);

CREATE TABLE employees (
    emp_id      INT PRIMARY KEY,
    first_name  VARCHAR(50) NOT NULL,
    last_name   VARCHAR(50) NOT NULL,
    email       VARCHAR(100),
    hire_date   DATE,
    job_title   VARCHAR(50),
    salary      DECIMAL(10,2),
    commission  DECIMAL(10,2),
    manager_id  INT,
    dept_id     INT
);

CREATE TABLE projects (
    project_id    INT PRIMARY KEY,
    project_name  VARCHAR(50),
    dept_id       INT,
    start_date    DATE,
    budget        DECIMAL(12,2)
);

CREATE TABLE assignments (
    emp_id      INT,
    project_id  INT,
    hours       INT
);

CREATE TABLE customers (
    customer_id    INT PRIMARY KEY,
    customer_name  VARCHAR(60),
    city           VARCHAR(40),
    country        VARCHAR(40),
    signup_date    DATE
);

CREATE TABLE products (
    product_id    INT PRIMARY KEY,
    product_name  VARCHAR(60),
    category      VARCHAR(40),
    price         DECIMAL(10,2),
    stock         INT
);

CREATE TABLE orders (
    order_id     INT PRIMARY KEY,
    customer_id  INT,
    order_date   DATE,
    status       VARCHAR(20)
);

CREATE TABLE order_items (
    order_id    INT,
    product_id  INT,
    quantity    INT,
    discount    INT
);

CREATE TABLE students (
    student_id    INT PRIMARY KEY,
    student_name  VARCHAR(50),
    dept          VARCHAR(30),
    city          VARCHAR(30)
);

CREATE TABLE marks (
    student_id  INT,
    subject     VARCHAR(30),
    score       INT
);

CREATE TABLE daily_sales (
    sale_date  DATE,
    amount     DECIMAL(10,2)
);

CREATE TABLE login_activity (
    user_id     INT,
    login_date  DATE
);

INSERT INTO departments VALUES
(1, 'Engineering', 'Bengaluru'),
(2, 'Sales',       'Mumbai'),
(3, 'HR',          'Chennai'),
(4, 'Finance',     'Delhi'),
(5, 'Marketing',   'Pune'),
(6, 'Support',     'Hyderabad'),
(7, 'Legal',       'Kolkata');

INSERT INTO employees VALUES
(1,  'Arun',    'Kumar',    'arun.kumar@corp.com',      '2018-03-12', 'CEO',                 250000, NULL, NULL, 1),
(2,  'Meena',   'Iyer',     'meena.iyer@corp.com',      '2019-06-01', 'Engineering Manager', 150000, NULL, 1,    1),
(3,  'Ravi',    'Shankar',  'ravi.shankar@corp.com',    '2019-01-15', 'Senior Developer',    110000, NULL, 2,    1),
(4,  'Priya',   'Nair',     'priya.nair@corp.com',      '2021-07-20', 'Developer',            80000, NULL, 2,    1),
(5,  'Karthik', 'Raja',     'karthik.raja@corp.com',    '2022-02-10', 'Developer',            75000, NULL, 2,    1),
(6,  'Divya',   'Menon',    'divya.menon@corp.com',     '2023-05-05', 'QA Engineer',          60000, NULL, 2,    1),
(7,  'Suresh',  'Babu',     'suresh.babu@corp.com',     '2019-09-09', 'Sales Manager',       130000, 5000, 1,    2),
(8,  'Anita',   'Desai',    'anita.desai@corp.com',     '2020-11-23', 'Sales Executive',      70000, 8000, 7,    2),
(9,  'Vikram',  'Singh',    'vikram.singh@corp.com',    '2021-03-17', 'Sales Executive',      68000, 6000, 7,    2),
(10, 'Neha',    'Gupta',    'neha.gupta@corp.com',      '2022-08-01', 'Sales Executive',      65000, NULL, 7,    2),
(11, 'Lakshmi', 'Narayan',  'lakshmi.narayan@corp.com', '2018-12-01', 'HR Manager',          120000, NULL, 1,    3),
(12, 'Farhan',  'Ali',      'farhan.ali@corp.com',      '2022-04-18', 'HR Executive',         55000, NULL, 11,   3),
(13, 'Sneha',   'Reddy',    'sneha.reddy@corp.com',     '2019-02-25', 'Finance Manager',     125000, NULL, 1,    4),
(14, 'Rahul',   'Verma',    'rahul.verma@corp.com',     '2021-10-10', 'Accountant',           62000, NULL, 13,   4),
(15, 'Pooja',   'Sharma',   'pooja.sharma@corp.com',    '2023-01-09', 'Accountant',           58000, NULL, 13,   4),
(16, 'Manoj',   'Pillai',   'manoj.pillai@corp.com',    '2020-06-30', 'Marketing Manager',   115000, NULL, 1,    5),
(17, 'Ishita',  'Roy',      'ishita.roy@corp.com',      '2022-12-12', 'Content Writer',       52000, NULL, 16,   5),
(18, 'Gopal',   'Krishnan', 'gopal.krishnan@corp.com',  '2024-02-02', 'Developer',            78000, NULL, 2,    1),
(19, 'Tara',    'Joseph',   'tara.joseph@corp.com',     '2024-07-15', 'Intern',               25000, NULL, 3,    1),
(20, 'Zoya',    'Khan',     'zoya.khan@corp.com',       '2023-09-21', 'Sales Executive',      65000, NULL, 7,    2),
(21, 'Dev',     'Anand',    'dev.anand@corp.com',       '2024-09-01', 'Consultant',           90000, NULL, NULL, NULL),
(22, 'Ravi',    'Teja',     'ravi.teja@corp.com',       '2022-10-03', 'Developer',            85000, NULL, 4,    1);

INSERT INTO projects VALUES
(101, 'Apollo', 1, '2023-01-01', 500000),
(102, 'Zephyr', 2, '2023-06-01', 300000),
(103, 'Orion',  1, '2024-01-15', 800000),
(104, 'Hermes', 5, '2024-03-01', 150000),
(105, 'Atlas',  4, '2022-09-01', 200000),
(106, 'Nova',   3, '2024-08-01',  90000);

INSERT INTO assignments VALUES
(3, 101, 120), (4, 101, 100), (5, 101, 90), (6, 101, 60), (2, 101, 40),
(3, 103, 80),  (4, 103, 110), (18, 103, 95), (22, 103, 100), (2, 103, 50),
(7, 102, 30),  (8, 102, 70),  (9, 102, 65),  (10, 102, 55),
(16, 104, 45), (17, 104, 80),
(13, 105, 35), (14, 105, 90), (15, 105, 85);

INSERT INTO customers VALUES
(1,  'Aarav Traders',    'Chennai',   'India',       '2022-01-10'),
(2,  'Bharat Stores',    'Mumbai',    'India',       '2022-03-15'),
(3,  'Cobalt Retail',    'Delhi',     'India',       '2022-05-20'),
(4,  'Delta Mart',       'Bengaluru', 'India',       '2022-08-02'),
(5,  'Eastern Emporium', 'Kolkata',   'India',       '2022-11-11'),
(6,  'Fresh Basket',     'Pune',      'India',       '2023-01-19'),
(7,  'Global Gadgets',   'Chennai',   'India',       '2023-02-14'),
(8,  'Harbor Supplies',  'Mumbai',    'India',       '2023-04-30'),
(9,  'Indus Goods',      'Delhi',     'India',       '2023-07-07'),
(10, 'Jupiter Mart',     'Bengaluru', 'India',       '2023-09-01'),
(11, 'Kiwi Corner',      'Auckland',  'New Zealand', '2023-10-10'),
(12, 'Lotus Bazaar',     'Pune',      'India',       '2024-01-05');

INSERT INTO products VALUES
(1,  'Laptop',       'Electronics', 55000,  25),
(2,  'Smartphone',   'Electronics', 22000,  60),
(3,  'Headphones',   'Electronics',  3000, 150),
(4,  'Office Chair', 'Furniture',    8500,  40),
(5,  'Desk',         'Furniture',   12000,  15),
(6,  'Notebook',     'Stationery',     60, 500),
(7,  'Pen Pack',     'Stationery',    120, 800),
(8,  'Backpack',     'Accessories',  1800,  90),
(9,  'Water Bottle', 'Accessories',   450,   0),
(10, 'Monitor',      'Electronics', 14000,  30);

INSERT INTO orders VALUES
(1001, 1,  '2023-01-15', 'Delivered'),
(1002, 2,  '2023-02-20', 'Delivered'),
(1003, 1,  '2023-03-05', 'Delivered'),
(1004, 3,  '2023-03-18', 'Cancelled'),
(1005, 4,  '2023-04-22', 'Delivered'),
(1006, 5,  '2023-05-09', 'Delivered'),
(1007, 2,  '2023-06-14', 'Delivered'),
(1008, 6,  '2023-07-01', 'Shipped'),
(1009, 7,  '2023-08-19', 'Delivered'),
(1010, 1,  '2023-09-25', 'Delivered'),
(1011, 8,  '2023-10-30', 'Delivered'),
(1012, 9,  '2023-11-11', 'Pending'),
(1013, 3,  '2023-12-24', 'Delivered'),
(1014, 4,  '2024-01-08', 'Delivered'),
(1015, 10, '2024-02-14', 'Delivered'),
(1016, 2,  '2024-03-03', 'Shipped'),
(1017, 5,  '2024-03-27', 'Delivered'),
(1018, 7,  '2024-04-16', 'Cancelled'),
(1019, 1,  '2024-05-21', 'Delivered'),
(1020, 11, '2024-06-12', 'Delivered'),
(1021, 6,  '2024-07-04', 'Delivered'),
(1022, 8,  '2024-08-18', 'Pending'),
(1023, 9,  '2024-09-09', 'Delivered'),
(1024, 10, '2024-10-30', 'Delivered');

INSERT INTO order_items VALUES
(1001, 1, 1, 0),  (1001, 3, 2, 5),
(1002, 2, 2, 0),  (1002, 10, 1, 0),
(1003, 7, 10, 0), (1003, 6, 20, 0),
(1004, 4, 2, 0),
(1005, 5, 1, 10), (1005, 4, 2, 5),
(1006, 8, 3, 0),  (1006, 6, 5, 0),
(1007, 1, 1, 5),  (1007, 3, 4, 0),
(1008, 2, 1, 0),
(1009, 10, 2, 0), (1009, 3, 1, 0),
(1010, 6, 30, 0), (1010, 7, 15, 0), (1010, 8, 1, 0),
(1011, 4, 4, 10),
(1012, 2, 3, 0),
(1013, 1, 2, 10), (1013, 10, 2, 0),
(1014, 3, 5, 0),  (1014, 8, 2, 5),
(1015, 5, 2, 0),  (1015, 4, 1, 0),
(1016, 1, 1, 0),  (1016, 10, 1, 0),
(1017, 2, 1, 5),  (1017, 3, 2, 0),
(1018, 8, 1, 0),
(1019, 1, 1, 0),  (1019, 3, 1, 0),
(1020, 2, 2, 0),
(1021, 6, 10, 0), (1021, 7, 10, 0),
(1022, 5, 1, 0),
(1023, 10, 3, 5), (1023, 8, 2, 0),
(1024, 1, 1, 10), (1024, 2, 1, 0);

INSERT INTO students VALUES
(1,  'Aditi',    'CSE',  'Chennai'),
(2,  'Bala',     'CSE',  'Karur'),
(3,  'Charan',   'ECE',  'Madurai'),
(4,  'Deepika',  'CSE',  'Karur'),
(5,  'Elango',   'ECE',  'Salem'),
(6,  'Fathima',  'IT',   'Chennai'),
(7,  'Gokul',    'IT',   'Trichy'),
(8,  'Harini',   'CSE',  'Salem'),
(9,  'Imran',    'ECE',  'Chennai'),
(10, 'Janani',   'IT',   'Karur');

INSERT INTO marks VALUES
(1, 'Maths', 92), (1, 'Physics', 88), (1, 'Chemistry', 90),
(2, 'Maths', 75), (2, 'Physics', 80), (2, 'Chemistry', 70),
(3, 'Maths', 60), (3, 'Physics', 72), (3, 'Chemistry', 65),
(4, 'Maths', 92), (4, 'Physics', 95), (4, 'Chemistry', 89),
(5, 'Maths', 55), (5, 'Physics', 48), (5, 'Chemistry', 62),
(6, 'Maths', 81), (6, 'Physics', 79), (6, 'Chemistry', 85),
(7, 'Maths', 67), (7, 'Physics', 70),
(8, 'Maths', 88), (8, 'Physics', 88), (8, 'Chemistry', 91),
(9, 'Maths', 40), (9, 'Physics', 52), (9, 'Chemistry', 45),
(10, 'Maths', 75), (10, 'Physics', 69), (10, 'Chemistry', 80);

INSERT INTO daily_sales VALUES
('2024-06-01', 1200), ('2024-06-02', 1500), ('2024-06-03',  900),
('2024-06-04', 2100), ('2024-06-05', 1800), ('2024-06-06', 2500),
('2024-06-07', 3000), ('2024-06-08', 1700), ('2024-06-09', 2200),
('2024-06-10', 2800);

INSERT INTO login_activity VALUES
(1, '2024-06-01'), (1, '2024-06-02'), (1, '2024-06-03'), (1, '2024-06-05'), (1, '2024-06-06'),
(2, '2024-06-01'), (2, '2024-06-03'), (2, '2024-06-04'), (2, '2024-06-05'), (2, '2024-06-06'), (2, '2024-06-07'),
(3, '2024-06-02'), (3, '2024-06-08'),
(4, '2024-06-04'), (4, '2024-06-05'), (4, '2024-06-06');


-- ====================================================================================
--  SECTION 1: BASIC RETRIEVAL AND FILTERING
-- ====================================================================================

-- Q1 [Easy] Display all records from the employees table.
SELECT *
FROM employees;

-- Q2 [Easy] Show the first name, last name and salary of every employee.
SELECT first_name, last_name, salary
FROM employees;

-- Q3 [Easy] List the distinct job titles in the company.
SELECT DISTINCT job_title
FROM employees;

-- Q4 [Easy] List employees who earn more than 80000.
SELECT *
FROM employees
WHERE salary > 80000;

-- Q5 [Easy] Find all employees working in department 2.
SELECT *
FROM employees
WHERE dept_id = 2;

-- Q6 [Easy] List employees hired after 31 December 2021.
SELECT first_name, last_name, hire_date
FROM employees
WHERE hire_date > '2021-12-31';

-- Q7 [Easy] List employees whose salary is between 60000 and 100000 (inclusive).
SELECT first_name, salary
FROM employees
WHERE salary BETWEEN 60000 AND 100000;

-- Q8 [Easy] Find employees whose job title is either Developer or QA Engineer.
SELECT first_name, job_title
FROM employees
WHERE job_title IN ('Developer', 'QA Engineer');

-- Q9 [Easy] Find employees whose first name starts with the letter 'A'.
SELECT first_name, last_name
FROM employees
WHERE first_name LIKE 'A%';

-- Q10 [Easy] Find employees whose last name ends with 'an'.
SELECT first_name, last_name
FROM employees
WHERE last_name LIKE '%an';

-- Q11 [Easy] Find employees whose first name contains the letters 'ar' anywhere.
SELECT first_name
FROM employees
WHERE first_name LIKE '%ar%';

-- Q12 [Easy] Find employees whose first name has exactly four characters.
SELECT first_name
FROM employees
WHERE first_name LIKE '____';

-- Q13 [Easy] List employees who do not receive any commission.
SELECT first_name, commission
FROM employees
WHERE commission IS NULL;

-- Q14 [Easy] List employees who receive a commission.
SELECT first_name, commission
FROM employees
WHERE commission IS NOT NULL;

-- Q15 [Easy] Find employees who have no manager (the top of the reporting hierarchy).
SELECT first_name, last_name, job_title
FROM employees
WHERE manager_id IS NULL;

-- Q16 [Easy] Find employees who are not assigned to any department.
SELECT first_name, last_name
FROM employees
WHERE dept_id IS NULL;

-- Q17 [Easy] Show the five highest paid employees.
SELECT first_name, salary
FROM employees
ORDER BY salary DESC
LIMIT 5;

-- Q18 [Easy] Show the three most recently hired employees.
SELECT first_name, hire_date
FROM employees
ORDER BY hire_date DESC
LIMIT 3;

-- Q19 [Easy] Sort employees by department ascending and, within a department, by salary descending.
SELECT dept_id, first_name, salary
FROM employees
ORDER BY dept_id ASC, salary DESC;

-- Q20 [Easy] List employees who are not in department 1 or department 2.
SELECT first_name, dept_id
FROM employees
WHERE dept_id NOT IN (1, 2);

-- Q21 [Easy] Display each employee's full name as a single column called full_name.
SELECT CONCAT(first_name, ' ', last_name) AS full_name
FROM employees;

-- Q22 [Easy] Show each employee's name and annual salary (monthly salary x 12) as annual_salary.
SELECT first_name, salary * 12 AS annual_salary
FROM employees;

-- Q23 [Medium] Find employees hired in the year 2022.
SELECT first_name, hire_date
FROM employees
WHERE EXTRACT(YEAR FROM hire_date) = 2022;

-- Q24 [Medium] Display employees 6 to 10 when ordered by emp_id (pagination).
SELECT emp_id, first_name
FROM employees
ORDER BY emp_id
LIMIT 5 OFFSET 5;


-- ====================================================================================
--  SECTION 2: AGGREGATE FUNCTIONS, GROUP BY AND HAVING
-- ====================================================================================

-- Q25 [Easy] Count the total number of employees.
SELECT COUNT(*) AS total_employees
FROM employees;

-- Q26 [Easy] Count how many employees have a commission value (COUNT ignores NULLs).
SELECT COUNT(commission) AS employees_with_commission
FROM employees;

-- Q27 [Easy] Find the total monthly salary bill of the company.
SELECT SUM(salary) AS total_salary
FROM employees;

-- Q28 [Easy] Find the average salary rounded to two decimal places.
SELECT ROUND(AVG(salary), 2) AS avg_salary
FROM employees;

-- Q29 [Easy] Find the highest and lowest salary in one query.
SELECT MAX(salary) AS highest, MIN(salary) AS lowest
FROM employees;

-- Q30 [Easy] Count employees in each department.
SELECT dept_id, COUNT(*) AS emp_count
FROM employees
GROUP BY dept_id;

-- Q31 [Easy] Find the average salary of each department.
SELECT dept_id, ROUND(AVG(salary), 2) AS avg_salary
FROM employees
GROUP BY dept_id;

-- Q32 [Easy] Find the total salary paid for each job title.
SELECT job_title, SUM(salary) AS total_salary
FROM employees
GROUP BY job_title;

-- Q33 [Medium] List departments that have more than three employees.
SELECT dept_id, COUNT(*) AS emp_count
FROM employees
GROUP BY dept_id
HAVING COUNT(*) > 3;

-- Q34 [Medium] List departments whose average salary is above 80000.
SELECT dept_id, AVG(salary) AS avg_salary
FROM employees
GROUP BY dept_id
HAVING AVG(salary) > 80000;

-- Q35 [Easy] Find the highest salary in each department.
SELECT dept_id, MAX(salary) AS max_salary
FROM employees
GROUP BY dept_id;

-- Q36 [Medium] Count employees for every combination of department and job title.
SELECT dept_id, job_title, COUNT(*) AS emp_count
FROM employees
GROUP BY dept_id, job_title
ORDER BY dept_id;

-- Q37 [Medium] Find job titles that are held by more than one employee.
SELECT job_title, COUNT(*) AS holders
FROM employees
GROUP BY job_title
HAVING COUNT(*) > 1;

-- Q38 [Easy] Count the number of orders placed by each customer.
SELECT customer_id, COUNT(*) AS order_count
FROM orders
GROUP BY customer_id;

-- Q39 [Easy] Count orders for each order status.
SELECT status, COUNT(*) AS order_count
FROM orders
GROUP BY status;

-- Q40 [Easy] Count the number of products in each category.
SELECT category, COUNT(*) AS product_count
FROM products
GROUP BY category;

-- Q41 [Easy] Find the average product price in each category.
SELECT category, ROUND(AVG(price), 2) AS avg_price
FROM products
GROUP BY category;

-- Q42 [Medium] Find the total stock value (price x stock) of each category.
SELECT category, SUM(price * stock) AS stock_value
FROM products
GROUP BY category;

-- Q43 [Medium] Find the category with the highest total stock value.
SELECT category, SUM(price * stock) AS stock_value
FROM products
GROUP BY category
ORDER BY stock_value DESC
LIMIT 1;

-- Q44 [Easy] Count how many different cities the customers come from.
SELECT COUNT(DISTINCT city) AS city_count
FROM customers;

-- Q45 [Easy] Count customers in each country.
SELECT country, COUNT(*) AS customer_count
FROM customers
GROUP BY country;

-- Q46 [Medium] Count how many employees were hired in each year.
SELECT EXTRACT(YEAR FROM hire_date) AS hire_year, COUNT(*) AS hires
FROM employees
GROUP BY EXTRACT(YEAR FROM hire_date)
ORDER BY hire_year;

-- Q47 [Medium] Find the years in which three or more employees were hired.
SELECT EXTRACT(YEAR FROM hire_date) AS hire_year, COUNT(*) AS hires
FROM employees
GROUP BY EXTRACT(YEAR FROM hire_date)
HAVING COUNT(*) >= 3;

-- Q48 [Easy] Find the total quantity sold for each product.
SELECT product_id, SUM(quantity) AS total_qty
FROM order_items
GROUP BY product_id
ORDER BY total_qty DESC;

-- Q49 [Easy] Find the total hours logged on each project.
SELECT project_id, SUM(hours) AS total_hours
FROM assignments
GROUP BY project_id;

-- Q50 [Medium] Find the three employees who have logged the most total hours.
SELECT emp_id, SUM(hours) AS total_hours
FROM assignments
GROUP BY emp_id
ORDER BY total_hours DESC
LIMIT 3;

-- Q51 [Easy] Find the earliest and latest order dates.
SELECT MIN(order_date) AS first_order, MAX(order_date) AS last_order
FROM orders;

-- Q52 [Easy] Find the total project budget for each department.
SELECT dept_id, SUM(budget) AS total_budget
FROM projects
GROUP BY dept_id;

-- Q53 [Easy] Find the average score of each subject.
SELECT subject, ROUND(AVG(score), 2) AS avg_score
FROM marks
GROUP BY subject;

-- Q54 [Medium] Find the total commission paid in each department, treating missing commission as zero.
SELECT dept_id, SUM(COALESCE(commission, 0)) AS total_commission
FROM employees
GROUP BY dept_id;

-- Q55 [Medium] Find the standard deviation and variance of employee salaries.
SELECT STDDEV(salary) AS salary_stddev, VARIANCE(salary) AS salary_variance
FROM employees;


-- ====================================================================================
--  SECTION 3: JOINS
-- ====================================================================================

-- Q56 [Easy] Show each employee's name together with their department name (INNER JOIN).
SELECT e.first_name, e.last_name, d.dept_name
FROM employees e
INNER JOIN departments d ON e.dept_id = d.dept_id;

-- Q57 [Easy] Show all employees with their department name, including employees who have no department (LEFT JOIN).
SELECT e.first_name, d.dept_name
FROM employees e
LEFT JOIN departments d ON e.dept_id = d.dept_id;

-- Q58 [Easy] Find departments that have no employees.
SELECT d.dept_name
FROM departments d
LEFT JOIN employees e ON d.dept_id = e.dept_id
WHERE e.emp_id IS NULL;

-- Q59 [Medium] Show every department with its employee count, including departments with zero employees.
SELECT d.dept_name, COUNT(e.emp_id) AS emp_count
FROM departments d
LEFT JOIN employees e ON d.dept_id = e.dept_id
GROUP BY d.dept_name
ORDER BY emp_count DESC;

-- Q60 [Medium] List each employee along with the name of their manager (self join).
SELECT e.first_name AS employee, m.first_name AS manager
FROM employees e
LEFT JOIN employees m ON e.manager_id = m.emp_id;

-- Q61 [Medium] Find employees who earn more than their manager.
SELECT e.first_name, e.salary, m.first_name AS manager, m.salary AS manager_salary
FROM employees e
JOIN employees m ON e.manager_id = m.emp_id
WHERE e.salary > m.salary;

-- Q62 [Medium] Find employees who were hired before their own manager.
SELECT e.first_name, e.hire_date, m.first_name AS manager, m.hire_date AS manager_hire_date
FROM employees e
JOIN employees m ON e.manager_id = m.emp_id
WHERE e.hire_date < m.hire_date;

-- Q63 [Medium] Show each manager with the number of employees reporting directly to them.
SELECT m.first_name AS manager, COUNT(e.emp_id) AS direct_reports
FROM employees m
JOIN employees e ON e.manager_id = m.emp_id
GROUP BY m.emp_id, m.first_name
ORDER BY direct_reports DESC;

-- Q64 [Medium] List every pair of employees who share the same manager (show each pair once).
SELECT a.first_name AS emp1, b.first_name AS emp2, a.manager_id
FROM employees a
JOIN employees b ON a.manager_id = b.manager_id AND a.emp_id < b.emp_id
ORDER BY a.manager_id;

-- Q65 [Medium] Show employee name, project name and hours worked (three-table join).
SELECT e.first_name, p.project_name, a.hours
FROM assignments a
JOIN employees e ON a.emp_id = e.emp_id
JOIN projects p ON a.project_id = p.project_id
ORDER BY p.project_name, a.hours DESC;

-- Q66 [Medium] Find projects that have nobody assigned to them.
SELECT p.project_name
FROM projects p
LEFT JOIN assignments a ON p.project_id = a.project_id
WHERE a.emp_id IS NULL;

-- Q67 [Medium] Find employees who are not assigned to any project.
SELECT e.first_name, e.last_name
FROM employees e
LEFT JOIN assignments a ON e.emp_id = a.emp_id
WHERE a.emp_id IS NULL;

-- Q68 [Medium] Show the number of employees working on each project.
SELECT p.project_name, COUNT(DISTINCT a.emp_id) AS team_size
FROM projects p
LEFT JOIN assignments a ON p.project_id = a.project_id
GROUP BY p.project_name;

-- Q69 [Medium] Find employees who work on more than one project.
SELECT e.first_name, COUNT(DISTINCT a.project_id) AS projects_count
FROM employees e
JOIN assignments a ON e.emp_id = a.emp_id
GROUP BY e.emp_id, e.first_name
HAVING COUNT(DISTINCT a.project_id) > 1;

-- Q70 [Medium] Show each project with its department name and total hours logged.
SELECT p.project_name, d.dept_name, COALESCE(SUM(a.hours), 0) AS total_hours
FROM projects p
JOIN departments d ON p.dept_id = d.dept_id
LEFT JOIN assignments a ON p.project_id = a.project_id
GROUP BY p.project_name, d.dept_name;

-- Q71 [Medium] List projects whose total logged hours exceed 250.
SELECT p.project_name, SUM(a.hours) AS total_hours
FROM projects p
JOIN assignments a ON p.project_id = a.project_id
GROUP BY p.project_name
HAVING SUM(a.hours) > 250;

-- Q72 [Medium] For each department show its name, headcount and total salary expense, highest expense first.
SELECT d.dept_name, COUNT(e.emp_id) AS headcount, COALESCE(SUM(e.salary), 0) AS salary_expense
FROM departments d
LEFT JOIN employees e ON d.dept_id = e.dept_id
GROUP BY d.dept_name
ORDER BY salary_expense DESC;

-- Q73 [Easy] List all orders with the name of the customer who placed them.
SELECT o.order_id, c.customer_name, o.order_date, o.status
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id;

-- Q74 [Medium] Find customers who have never placed an order.
SELECT c.customer_name
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

-- Q75 [Medium] Show every customer with their number of orders, including customers with none.
SELECT c.customer_name, COUNT(o.order_id) AS order_count
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY order_count DESC;

-- Q76 [Medium] Show order id, customer name, product name and quantity for every order line (four-table join).
SELECT o.order_id, c.customer_name, p.product_name, oi.quantity
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
ORDER BY o.order_id;

-- Q77 [Medium] Calculate the value of every order after discount (quantity x price x (1 - discount/100)).
SELECT oi.order_id, SUM(oi.quantity * p.price * (1 - oi.discount / 100.0)) AS order_value
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY oi.order_id
ORDER BY oi.order_id;

-- Q78 [Medium] Find the total revenue generated by each customer, excluding cancelled orders.
SELECT c.customer_name, SUM(oi.quantity * p.price * (1 - oi.discount / 100.0)) AS revenue
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.status <> 'Cancelled'
GROUP BY c.customer_id, c.customer_name
ORDER BY revenue DESC;

-- Q79 [Medium] Find the total revenue of each product category (cancelled orders excluded).
SELECT p.category, SUM(oi.quantity * p.price * (1 - oi.discount / 100.0)) AS revenue
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.status <> 'Cancelled'
GROUP BY p.category
ORDER BY revenue DESC;

-- Q80 [Medium] Find the top three customers by revenue (cancelled orders excluded).
SELECT c.customer_name, SUM(oi.quantity * p.price * (1 - oi.discount / 100.0)) AS revenue
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.status <> 'Cancelled'
GROUP BY c.customer_id, c.customer_name
ORDER BY revenue DESC
LIMIT 3;

-- Q81 [Medium] List products that have never been ordered.
SELECT p.product_name
FROM products p
LEFT JOIN order_items oi ON p.product_id = oi.product_id
WHERE oi.order_id IS NULL;

-- Q82 [Medium] Find the distinct products bought by customers located in Chennai.
SELECT DISTINCT p.product_name
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE c.city = 'Chennai';

-- Q83 [Medium] Show city-wise revenue for delivered orders only.
SELECT c.city, SUM(oi.quantity * p.price * (1 - oi.discount / 100.0)) AS revenue
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.status = 'Delivered'
GROUP BY c.city
ORDER BY revenue DESC;

-- Q84 [Medium] Show the monthly revenue for the year 2023 (cancelled orders excluded).
SELECT EXTRACT(MONTH FROM o.order_date) AS month_no, SUM(oi.quantity * p.price * (1 - oi.discount / 100.0)) AS revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE EXTRACT(YEAR FROM o.order_date) = 2023 AND o.status <> 'Cancelled'
GROUP BY EXTRACT(MONTH FROM o.order_date)
ORDER BY month_no;

-- Q85 [Medium] Find colleagues who work in the same department as Priya Nair (excluding Priya).
SELECT e2.first_name, e2.last_name
FROM employees e1
JOIN employees e2 ON e1.dept_id = e2.dept_id AND e1.emp_id <> e2.emp_id
WHERE e1.first_name = 'Priya' AND e1.last_name = 'Nair';

-- Q86 [Medium] Generate every combination of customer city and product category using CROSS JOIN.
SELECT DISTINCT c.city, p.category
FROM customers c
CROSS JOIN products p
ORDER BY c.city, p.category;

-- Q87 [Hard] Emulate a FULL OUTER JOIN between employees and departments (MySQL has none) using LEFT JOIN, UNION and RIGHT JOIN.
SELECT e.first_name, d.dept_name
FROM employees e
LEFT JOIN departments d ON e.dept_id = d.dept_id
UNION SELECT e.first_name, d.dept_name
FROM employees e
RIGHT JOIN departments d ON e.dept_id = d.dept_id;

-- Q88 [Medium] Show each student's name with their total score across all subjects.
SELECT s.student_name, SUM(m.score) AS total_score
FROM students s
JOIN marks m ON s.student_id = m.student_id
GROUP BY s.student_id, s.student_name
ORDER BY total_score DESC;

-- Q89 [Medium] List employees who work in departments located in Bengaluru.
SELECT e.first_name, d.dept_name, d.location
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id
WHERE d.location = 'Bengaluru';

-- Q90 [Medium] Show each department's name with the name of its manager (the employee whose title ends with 'Manager').
SELECT d.dept_name, e.first_name AS manager
FROM departments d
LEFT JOIN employees e ON d.dept_id = e.dept_id AND e.job_title LIKE '%Manager'
ORDER BY d.dept_id;


-- ====================================================================================
--  SECTION 4: SUBQUERIES
-- ====================================================================================

-- Q91 [Easy] Find employees who earn more than the company's average salary.
SELECT first_name, salary
FROM employees
WHERE salary > (SELECT AVG(salary)
    FROM employees);

-- Q92 [Easy] Find the employee with the highest salary using a subquery.
SELECT first_name, salary
FROM employees
WHERE salary = (SELECT MAX(salary)
    FROM employees);

-- Q93 [Medium] Find the second highest salary using a subquery.
SELECT MAX(salary) AS second_highest
FROM employees
WHERE salary < (SELECT MAX(salary)
    FROM employees);

-- Q94 [Medium] Find employees who earn more than the average salary of their own department (correlated subquery).
SELECT e.first_name, e.dept_id, e.salary
FROM employees e
WHERE e.salary > (SELECT AVG(salary)
    FROM employees
    WHERE dept_id = e.dept_id);

-- Q95 [Easy] Find employees who work in the Sales department using IN with a subquery.
SELECT first_name
FROM employees
WHERE dept_id IN (SELECT dept_id
    FROM departments
    WHERE dept_name = 'Sales');

-- Q96 [Medium] Find departments that have no employees using NOT EXISTS.
SELECT d.dept_name
FROM departments d
WHERE NOT EXISTS (SELECT 1
    FROM employees e
    WHERE e.dept_id = d.dept_id);

-- Q97 [Medium] Find customers who have placed at least one order using EXISTS.
SELECT c.customer_name
FROM customers c
WHERE EXISTS (SELECT 1
    FROM orders o
    WHERE o.customer_id = c.customer_id);

-- Q98 [Medium] Find customers who have never placed an order using NOT EXISTS.
SELECT c.customer_name
FROM customers c
WHERE NOT EXISTS (SELECT 1
    FROM orders o
    WHERE o.customer_id = c.customer_id);

-- Q99 [Medium] Find products that were never ordered using NOT IN.
SELECT product_name
FROM products
WHERE product_id NOT IN (SELECT product_id
    FROM order_items);

-- Q100 [Medium] Find employees who are managers (someone reports to them).
SELECT first_name, job_title
FROM employees
WHERE emp_id IN (SELECT DISTINCT manager_id
    FROM employees
    WHERE manager_id IS NOT NULL);

-- Q101 [Medium] Find employees who are not managers.
SELECT first_name, job_title
FROM employees
WHERE emp_id NOT IN (SELECT manager_id
    FROM employees
    WHERE manager_id IS NOT NULL);

-- Q102 [Medium] Find employees who earn more than every employee of department 3 (ALL).
SELECT first_name, salary
FROM employees
WHERE salary > ALL (SELECT salary
    FROM employees
    WHERE dept_id = 3);

-- Q103 [Medium] Find employees who earn more than at least one employee of department 3 (ANY).
SELECT first_name, salary
FROM employees
WHERE salary > ANY (SELECT salary
    FROM employees
    WHERE dept_id = 3);

-- Q104 [Medium] Find orders whose total value is above the average order value (derived table).
SELECT t.order_id, t.order_value
FROM (SELECT oi.order_id, SUM(oi.quantity * p.price * (1 - oi.discount / 100.0)) AS order_value
    FROM order_items oi
    JOIN products p ON oi.product_id = p.product_id
    GROUP BY oi.order_id) t
WHERE t.order_value > (SELECT AVG(x.v)
    FROM (SELECT SUM(oi.quantity * p.price * (1 - oi.discount / 100.0)) AS v
        FROM order_items oi
        JOIN products p ON oi.product_id = p.product_id
        GROUP BY oi.order_id) x)
ORDER BY t.order_value DESC;

-- Q105 [Medium] Find the highest paid employee in each department using a correlated subquery.
SELECT first_name, dept_id, salary
FROM employees e
WHERE salary = (SELECT MAX(salary)
    FROM employees
    WHERE dept_id = e.dept_id)
ORDER BY dept_id;

-- Q106 [Medium] Find products priced above the average price of their own category.
SELECT p.product_name, p.category, p.price
FROM products p
WHERE p.price > (SELECT AVG(price)
    FROM products
    WHERE category = p.category);

-- Q107 [Medium] Find the employees who were hired on the earliest hire date of their department.
SELECT first_name, dept_id, hire_date
FROM employees e
WHERE hire_date = (SELECT MIN(hire_date)
    FROM employees
    WHERE dept_id = e.dept_id)
ORDER BY dept_id;

-- Q108 [Hard] Find departments whose total salary expense is higher than the average departmental expense.
SELECT dept_id, SUM(salary) AS dept_total
FROM employees
WHERE dept_id IS NOT NULL
GROUP BY dept_id
HAVING SUM(salary) > (SELECT AVG(t.total)
    FROM (SELECT SUM(salary) AS total
        FROM employees
        WHERE dept_id IS NOT NULL
        GROUP BY dept_id) t);

-- Q109 [Medium] Find employees who share their salary with at least one other employee.
SELECT first_name, salary
FROM employees e
WHERE EXISTS (SELECT 1
    FROM employees x
    WHERE x.salary = e.salary AND x.emp_id <> e.emp_id);

-- Q110 [Medium] Show each employee with the company average salary and the difference from it (scalar subquery in SELECT).
SELECT first_name, salary, (SELECT AVG(salary)
    FROM employees) AS company_avg, salary - (SELECT AVG(salary)
    FROM employees) AS diff
FROM employees;

-- Q111 [Medium] Find employees whose manager works in a different department.
SELECT e.first_name, e.dept_id, e.manager_id
FROM employees e
WHERE e.dept_id <> (SELECT m.dept_id
    FROM employees m
    WHERE m.emp_id = e.manager_id);

-- Q112 [Medium] Find customers who have bought a Laptop.
SELECT customer_name
FROM customers
WHERE customer_id IN (SELECT o.customer_id
    FROM orders o
    WHERE o.order_id IN (SELECT oi.order_id
        FROM order_items oi
        WHERE oi.product_id = (SELECT product_id
            FROM products
            WHERE product_name = 'Laptop')));

-- Q113 [Hard] Find customers who have bought both a Laptop and Headphones.
SELECT c.customer_name
FROM customers c
WHERE c.customer_id IN (SELECT o.customer_id
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE p.product_name = 'Laptop') AND c.customer_id IN (SELECT o.customer_id
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE p.product_name = 'Headphones');

-- Q114 [Hard] Find customers who bought a Laptop but never bought a Monitor.
SELECT c.customer_name
FROM customers c
WHERE c.customer_id IN (SELECT o.customer_id
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE p.product_name = 'Laptop') AND c.customer_id NOT IN (SELECT o.customer_id
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE p.product_name = 'Monitor');

-- Q115 [Medium] Find students who scored above the Maths average in Maths.
SELECT s.student_name, m.score
FROM students s
JOIN marks m ON s.student_id = m.student_id
WHERE m.subject = 'Maths' AND m.score > (SELECT AVG(score)
    FROM marks
    WHERE subject = 'Maths');

-- Q116 [Medium] Find the student with the highest total score.
SELECT s.student_name, SUM(m.score) AS total
FROM students s
JOIN marks m ON s.student_id = m.student_id
GROUP BY s.student_id, s.student_name
HAVING SUM(m.score) = (SELECT MAX(t.total)
    FROM (SELECT SUM(score) AS total
        FROM marks
        GROUP BY student_id) t);

-- Q117 [Medium] Find the employees who work on the project named Apollo.
SELECT first_name, last_name
FROM employees
WHERE emp_id IN (SELECT emp_id
    FROM assignments
    WHERE project_id = (SELECT project_id
        FROM projects
        WHERE project_name = 'Apollo'));

-- Q118 [Easy] Find projects whose budget is above the average project budget.
SELECT project_name, budget
FROM projects
WHERE budget > (SELECT AVG(budget)
    FROM projects);

-- Q119 [Medium] Find the orders that were placed on the most recent order date.
SELECT order_id, customer_id, order_date
FROM orders
WHERE order_date = (SELECT MAX(order_date)
    FROM orders);


-- ====================================================================================
--  SECTION 5: WINDOW FUNCTIONS
-- ====================================================================================

-- Q120 [Medium] Assign a row number to each employee ordered by salary (highest first).
SELECT first_name, salary, ROW_NUMBER() OVER (ORDER BY salary DESC) AS row_num
FROM employees;

-- Q121 [Medium] Rank employees by salary using RANK (ties share a rank and leave gaps).
SELECT first_name, salary, RANK() OVER (ORDER BY salary DESC) AS salary_rank
FROM employees;

-- Q122 [Medium] Rank employees by salary using DENSE_RANK (ties share a rank, no gaps).
SELECT first_name, salary, DENSE_RANK() OVER (ORDER BY salary DESC) AS salary_rank
FROM employees;

-- Q123 [Medium] Rank employees within their own department by salary.
SELECT dept_id, first_name, salary, RANK() OVER (PARTITION BY dept_id ORDER BY salary DESC) AS dept_rank
FROM employees
WHERE dept_id IS NOT NULL;

-- Q124 [Medium] Find the top two earners in each department.
SELECT *
FROM (SELECT dept_id, first_name, salary, DENSE_RANK() OVER (PARTITION BY dept_id ORDER BY salary DESC) AS rnk
    FROM employees
    WHERE dept_id IS NOT NULL) t
WHERE rnk <= 2
ORDER BY dept_id, rnk;

-- Q125 [Medium] Find the employee with the third highest salary in each department (where one exists).
SELECT *
FROM (SELECT dept_id, first_name, salary, DENSE_RANK() OVER (PARTITION BY dept_id ORDER BY salary DESC) AS rnk
    FROM employees
    WHERE dept_id IS NOT NULL) t
WHERE rnk = 3;

-- Q126 [Medium] Show each employee's salary next to the total salary of their department.
SELECT first_name, dept_id, salary, SUM(salary) OVER (PARTITION BY dept_id) AS dept_total
FROM employees;

-- Q127 [Medium] Show what percentage of its department's total salary each employee earns.
SELECT first_name, dept_id, salary, ROUND(100.0 * salary / SUM(salary) OVER (PARTITION BY dept_id), 2) AS pct_of_dept
FROM employees
WHERE dept_id IS NOT NULL;

-- Q128 [Medium] Show each salary with the department average and the difference from that average.
SELECT first_name, dept_id, salary, ROUND(AVG(salary) OVER (PARTITION BY dept_id), 2) AS dept_avg, ROUND(salary - AVG(salary) OVER (PARTITION BY dept_id), 2) AS diff
FROM employees
WHERE dept_id IS NOT NULL;

-- Q129 [Medium] Show a running total of salaries in the order employees were hired.
SELECT first_name, hire_date, salary, SUM(salary) OVER (ORDER BY hire_date, emp_id) AS running_total
FROM employees;

-- Q130 [Medium] For each employee show the salary of the previously hired employee using LAG.
SELECT first_name, hire_date, salary, LAG(salary) OVER (ORDER BY hire_date, emp_id) AS prev_salary
FROM employees;

-- Q131 [Medium] For each employee show the salary of the next hired employee using LEAD.
SELECT first_name, hire_date, salary, LEAD(salary) OVER (ORDER BY hire_date, emp_id) AS next_salary
FROM employees;

-- Q132 [Medium] Show how much each salary differs from the previously hired employee's salary.
SELECT first_name, hire_date, salary, salary - LAG(salary) OVER (ORDER BY hire_date, emp_id) AS change_from_prev
FROM employees;

-- Q133 [Medium] Show each employee with the name of the highest paid person in their department (FIRST_VALUE).
SELECT first_name, dept_id, salary, FIRST_VALUE(first_name) OVER (PARTITION BY dept_id ORDER BY salary DESC) AS top_earner
FROM employees
WHERE dept_id IS NOT NULL;

-- Q134 [Hard] Show each employee with the lowest paid person in their department using LAST_VALUE with a full frame.
SELECT first_name, dept_id, salary, LAST_VALUE(first_name) OVER (PARTITION BY dept_id ORDER BY salary DESC ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS lowest_paid
FROM employees
WHERE dept_id IS NOT NULL;

-- Q135 [Medium] Split employees into four salary quartiles using NTILE.
SELECT first_name, salary, NTILE(4) OVER (ORDER BY salary DESC) AS quartile
FROM employees;

-- Q136 [Medium] Calculate the PERCENT_RANK of each employee's salary.
SELECT first_name, salary, ROUND(PERCENT_RANK() OVER (ORDER BY salary), 3) AS pct_rank
FROM employees;

-- Q137 [Medium] Calculate the cumulative distribution (CUME_DIST) of salaries.
SELECT first_name, salary, ROUND(CUME_DIST() OVER (ORDER BY salary), 3) AS cume_dist
FROM employees;

-- Q138 [Medium] Calculate a three-day moving average of daily sales.
SELECT sale_date, amount, ROUND(AVG(amount) OVER (ORDER BY sale_date ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2) AS moving_avg_3d
FROM daily_sales;

-- Q139 [Medium] Calculate the cumulative (running) total of daily sales.
SELECT sale_date, amount, SUM(amount) OVER (ORDER BY sale_date) AS cumulative_sales
FROM daily_sales;

-- Q140 [Medium] Show the day-over-day change in sales.
SELECT sale_date, amount, amount - LAG(amount) OVER (ORDER BY sale_date) AS day_change
FROM daily_sales;

-- Q141 [Medium] Show the day-over-day percentage change in sales.
SELECT sale_date, amount, ROUND(100.0 * (amount - LAG(amount) OVER (ORDER BY sale_date)) / LAG(amount) OVER (ORDER BY sale_date), 2) AS pct_change
FROM daily_sales;

-- Q142 [Medium] Number each customer's orders in date order (1 = first order).
SELECT customer_id, order_id, order_date, ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date) AS order_seq
FROM orders;

-- Q143 [Medium] Find the first order placed by each customer.
SELECT *
FROM (SELECT customer_id, order_id, order_date, ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date) AS rn
    FROM orders) t
WHERE rn = 1;

-- Q144 [Medium] Find the most recent order placed by each customer.
SELECT *
FROM (SELECT customer_id, order_id, order_date, ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date DESC) AS rn
    FROM orders) t
WHERE rn = 1;

-- Q145 [Medium] Show the previous order date for every order of every customer using LAG.
SELECT customer_id, order_id, order_date, LAG(order_date) OVER (PARTITION BY customer_id ORDER BY order_date) AS prev_order_date
FROM orders;

-- Q146 [Medium] Rank students by their total score (ties share a rank).
SELECT s.student_name, SUM(m.score) AS total, RANK() OVER (ORDER BY SUM(m.score) DESC) AS class_rank
FROM students s
JOIN marks m ON s.student_id = m.student_id
GROUP BY s.student_id, s.student_name;

-- Q147 [Medium] Rank students within each subject.
SELECT m.subject, s.student_name, m.score, DENSE_RANK() OVER (PARTITION BY m.subject ORDER BY m.score DESC) AS subject_rank
FROM marks m
JOIN students s ON m.student_id = s.student_id
ORDER BY m.subject, subject_rank;

-- Q148 [Medium] Find the topper (highest score) of every subject, including ties.
SELECT subject, student_name, score
FROM (SELECT m.subject, s.student_name, m.score, RANK() OVER (PARTITION BY m.subject ORDER BY m.score DESC) AS rnk
    FROM marks m
    JOIN students s ON m.student_id = s.student_id) t
WHERE rnk = 1;

-- Q149 [Medium] Show cumulative hours logged on each project, ordered by hours.
SELECT project_id, emp_id, hours, SUM(hours) OVER (PARTITION BY project_id ORDER BY hours DESC, emp_id) AS cumulative_hours
FROM assignments;


-- ====================================================================================
--  SECTION 6: COMMON TABLE EXPRESSIONS (CTE) AND RECURSIVE QUERIES
-- ====================================================================================

-- Q150 [Medium] Use a CTE to compute department average salary and list employees above it.
WITH dept_avg AS (SELECT dept_id, AVG(salary) AS avg_sal
    FROM employees
    GROUP BY dept_id) SELECT e.first_name, e.salary, ROUND(d.avg_sal, 2) AS dept_avg
FROM employees e
JOIN dept_avg d ON e.dept_id = d.dept_id
WHERE e.salary > d.avg_sal;

-- Q151 [Medium] Use two CTEs: one for department totals and one for the company total, then show each department's share.
WITH dept_total AS (SELECT dept_id, SUM(salary) AS total
    FROM employees
    WHERE dept_id IS NOT NULL
    GROUP BY dept_id), company AS (SELECT SUM(salary) AS grand
    FROM employees
    WHERE dept_id IS NOT NULL) SELECT d.dept_id, d.total, ROUND(100.0 * d.total / c.grand, 2) AS pct_share
FROM dept_total d
CROSS JOIN company c
ORDER BY pct_share DESC;

-- Q152 [Medium] Use a CTE to compute customer revenue and return the top three customers.
WITH cust_rev AS (SELECT o.customer_id, SUM(oi.quantity * p.price * (1 - oi.discount / 100.0)) AS revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE o.status <> 'Cancelled'
    GROUP BY o.customer_id) SELECT c.customer_name, ROUND(r.revenue, 2) AS revenue
FROM cust_rev r
JOIN customers c ON r.customer_id = c.customer_id
ORDER BY r.revenue DESC
LIMIT 3;

-- Q153 [Medium] Use a CTE with a window function to list the highest paid employee in every department.
WITH ranked AS (SELECT dept_id, first_name, salary, ROW_NUMBER() OVER (PARTITION BY dept_id ORDER BY salary DESC) AS rn
    FROM employees
    WHERE dept_id IS NOT NULL) SELECT dept_id, first_name, salary
FROM ranked
WHERE rn = 1
ORDER BY dept_id;

-- Q154 [Hard] Use a CTE to calculate month-over-month revenue growth.
WITH monthly AS (SELECT EXTRACT(YEAR FROM o.order_date) AS yr, EXTRACT(MONTH FROM o.order_date) AS mn, SUM(oi.quantity * p.price * (1 - oi.discount / 100.0)) AS revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE o.status <> 'Cancelled'
    GROUP BY EXTRACT(YEAR FROM o.order_date), EXTRACT(MONTH FROM o.order_date)) SELECT yr, mn, ROUND(revenue, 2) AS revenue, ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY yr, mn)) / LAG(revenue) OVER (ORDER BY yr, mn), 2) AS mom_growth_pct
FROM monthly
ORDER BY yr, mn;

-- Q155 [Medium] Use a CTE to show each order status with its count and percentage share of all orders.
WITH status_counts AS (SELECT status, COUNT(*) AS cnt
    FROM orders
    GROUP BY status) SELECT status, cnt, ROUND(100.0 * cnt / (SELECT SUM(cnt)
    FROM status_counts), 2) AS pct
FROM status_counts
ORDER BY cnt DESC;

-- Q156 [Medium] Use a recursive CTE to generate the numbers 1 to 10.
WITH RECURSIVE nums AS (SELECT 1 AS n
    UNION ALL SELECT n + 1
    FROM nums
    WHERE n < 10) SELECT n
FROM nums;

-- Q157 [Medium] Use a recursive CTE to generate the factorials of 1 to 8.
WITH RECURSIVE fact AS (SELECT 1 AS n, 1 AS f
    UNION ALL SELECT n + 1, f * (n + 1)
    FROM fact
    WHERE n < 8) SELECT n, f
FROM fact;

-- Q158 [Medium] Use a recursive CTE to generate the first ten Fibonacci numbers.
WITH RECURSIVE fib AS (SELECT 1 AS n, 0 AS a, 1 AS b
    UNION ALL SELECT n + 1, b, a + b
    FROM fib
    WHERE n < 10) SELECT n, a AS fibonacci
FROM fib;

-- Q159 [Hard] Use a recursive CTE to print the employee hierarchy, starting from employees who have no manager, with the level of each employee.
WITH RECURSIVE org AS (SELECT emp_id, first_name, manager_id, 1 AS lvl
    FROM employees
    WHERE manager_id IS NULL
    UNION ALL SELECT e.emp_id, e.first_name, e.manager_id, o.lvl + 1
    FROM employees e
    JOIN org o ON e.manager_id = o.emp_id) SELECT emp_id, first_name, lvl
FROM org
ORDER BY lvl, emp_id;

-- Q160 [Hard] Use a recursive CTE to find every employee who reports (directly or indirectly) to Meena Iyer (emp_id 2).
WITH RECURSIVE subs AS (SELECT emp_id, first_name, manager_id
    FROM employees
    WHERE manager_id = 2
    UNION ALL SELECT e.emp_id, e.first_name, e.manager_id
    FROM employees e
    JOIN subs s ON e.manager_id = s.emp_id) SELECT emp_id, first_name
FROM subs
ORDER BY emp_id;

-- Q161 [Hard] Use a recursive CTE to show the chain of command from employee 6 (Divya) up to the CEO.
WITH RECURSIVE chain AS (SELECT emp_id, first_name, manager_id, 0 AS steps_up
    FROM employees
    WHERE emp_id = 6
    UNION ALL SELECT e.emp_id, e.first_name, e.manager_id, c.steps_up + 1
    FROM employees e
    JOIN chain c ON e.emp_id = c.manager_id) SELECT steps_up, first_name
FROM chain
ORDER BY steps_up;

-- Q162 [Hard] Use a recursive CTE to build a text path such as 'Arun > Meena > Ravi' for every employee.
WITH RECURSIVE paths AS (SELECT emp_id, manager_id, CAST(first_name AS CHAR(200)) AS path
    FROM employees
    WHERE manager_id IS NULL
    UNION ALL SELECT e.emp_id, e.manager_id, CAST(CONCAT(p.path, ' > ', e.first_name) AS CHAR(200))
    FROM employees e
    JOIN paths p ON e.manager_id = p.emp_id) SELECT emp_id, path
FROM paths
ORDER BY path;

-- Q163 [Medium] Use a recursive CTE to generate a calendar of seven consecutive dates starting on 2024-06-01.
WITH RECURSIVE cal AS (SELECT CAST('2024-06-01' AS DATE) AS d
    UNION ALL SELECT d + INTERVAL 1 DAY
    FROM cal
    WHERE d < CAST('2024-06-07' AS DATE)) SELECT d
FROM cal;

-- Q164 [Hard] Use a recursive CTE to count how many employees sit at each level of the hierarchy.
WITH RECURSIVE org AS (SELECT emp_id, 1 AS lvl
    FROM employees
    WHERE manager_id IS NULL
    UNION ALL SELECT e.emp_id, o.lvl + 1
    FROM employees e
    JOIN org o ON e.manager_id = o.emp_id) SELECT lvl, COUNT(*) AS headcount
FROM org
GROUP BY lvl
ORDER BY lvl;


-- ====================================================================================
--  SECTION 7: STRING, DATE AND NUMERIC FUNCTIONS, AND CASE
-- ====================================================================================

-- Q165 [Easy] Show employee first names in upper case and last names in lower case.
SELECT UPPER(first_name) AS first_upper, LOWER(last_name) AS last_lower
FROM employees;

-- Q166 [Easy] Show the length of each employee's first name.
SELECT first_name, LENGTH(first_name) AS name_length
FROM employees;

-- Q167 [Easy] Show the first three letters of each first name.
SELECT first_name, LEFT(first_name, 3) AS short_name
FROM employees;

-- Q168 [Easy] Extract the first three characters of each last name using SUBSTRING.
SELECT last_name, SUBSTRING(last_name, 1, 3) AS part
FROM employees;

-- Q169 [Medium] Extract the domain part of each email address (the text after @).
SELECT email, SUBSTRING(email FROM POSITION('@' IN email) + 1) AS domain
FROM employees;

-- Q170 [Medium] Extract the user name part of each email address (the text before @).
SELECT email, SUBSTRING(email, 1, POSITION('@' IN email) - 1) AS user_name
FROM employees;

-- Q171 [Easy] Replace the word 'Developer' with 'Dev' in job titles.
SELECT job_title, REPLACE(job_title, 'Developer', 'Dev') AS short_title
FROM employees;

-- Q172 [Easy] Remove leading and trailing spaces from the text '   SQL   ' and show its length before and after.
SELECT LENGTH('   SQL   ') AS before_trim, LENGTH(TRIM('   SQL   ')) AS after_trim;

-- Q173 [Medium] Create initials for each employee (first letter of first name plus first letter of last name).
SELECT first_name, last_name, CONCAT(LEFT(first_name, 1), LEFT(last_name, 1)) AS initials
FROM employees;

-- Q174 [Medium] Find employees whose full name is longer than 12 characters.
SELECT CONCAT(first_name, ' ', last_name) AS full_name, LENGTH(CONCAT(first_name, ' ', last_name)) AS len
FROM employees
WHERE LENGTH(CONCAT(first_name, ' ', last_name)) > 12;

-- Q175 [Medium] Display employee ids padded with zeros to five digits (for example 00007).
SELECT emp_id, LPAD(CAST(emp_id AS CHAR(10)), 5, '0') AS padded_id
FROM employees;

-- Q176 [Easy] Show each first name reversed.
SELECT first_name, REVERSE(first_name) AS reversed_name
FROM employees;

-- Q177 [Medium] Count how many times the letter 'a' appears in each first name (case-insensitive).
SELECT first_name, LENGTH(first_name) - LENGTH(REPLACE(LOWER(first_name), 'a', '')) AS a_count
FROM employees;

-- Q178 [Medium] Label each employee's salary as Low (below 60000), Medium (60000 to 99999) or High (100000 and above).
SELECT first_name, salary, CASE WHEN salary < 60000 THEN 'Low' WHEN salary < 100000 THEN 'Medium' ELSE 'High' END AS salary_band
FROM employees;

-- Q179 [Medium] Show 'Eligible' for employees who have a commission and 'Not eligible' for the rest.
SELECT first_name, CASE WHEN commission IS NOT NULL THEN 'Eligible' ELSE 'Not eligible' END AS commission_status
FROM employees;

-- Q180 [Medium] Compute a bonus: 10 percent of salary for Sales (dept 2), 5 percent for everyone else.
SELECT first_name, dept_id, salary, CASE WHEN dept_id = 2 THEN salary * 0.10 ELSE salary * 0.05 END AS bonus
FROM employees;

-- Q181 [Medium] Classify employees as Veteran (hired before 2020), Experienced (2020 to 2022) or New (2023 onward).
SELECT first_name, hire_date, CASE WHEN EXTRACT(YEAR FROM hire_date) < 2020 THEN 'Veteran' WHEN EXTRACT(YEAR FROM hire_date) <= 2022 THEN 'Experienced' ELSE 'New' END AS tenure_group
FROM employees;

-- Q182 [Medium] Count how many employees fall into each salary band using conditional aggregation.
SELECT SUM(CASE WHEN salary < 60000 THEN 1 ELSE 0 END) AS low_count, SUM(CASE WHEN salary >= 60000 AND salary < 100000 THEN 1 ELSE 0 END) AS medium_count, SUM(CASE WHEN salary >= 100000 THEN 1 ELSE 0 END) AS high_count
FROM employees;

-- Q183 [Medium] Show total compensation (salary plus commission) using COALESCE for missing commission.
SELECT first_name, salary, commission, salary + COALESCE(commission, 0) AS total_compensation
FROM employees;

-- Q184 [Medium] Use NULLIF to avoid a divide-by-zero error when computing commission as a percentage of salary.
SELECT first_name, salary, commission, ROUND(100.0 * COALESCE(commission, 0) / NULLIF(salary, 0), 2) AS commission_pct
FROM employees;

-- Q185 [Easy] Round the average salary, and show its ceiling and floor.
SELECT ROUND(AVG(salary), 0) AS rounded, CEIL(AVG(salary)) AS ceiling_val, FLOOR(AVG(salary)) AS floor_val
FROM employees;

-- Q186 [Easy] List employees whose emp_id is an even number using MOD.
SELECT emp_id, first_name
FROM employees
WHERE MOD(emp_id, 2) = 0;

-- Q187 [Easy] Show the absolute difference between each salary and 70000.
SELECT first_name, salary, ABS(salary - 70000) AS gap_from_70k
FROM employees;

-- Q188 [Medium] Show the year, month and day of each employee's hire date as separate columns.
SELECT first_name, EXTRACT(YEAR FROM hire_date) AS yr, EXTRACT(MONTH FROM hire_date) AS mn, EXTRACT(DAY FROM hire_date) AS dy
FROM employees;

-- Q189 [Medium] Find employees hired in the first quarter (January to March) of any year.
SELECT first_name, hire_date
FROM employees
WHERE EXTRACT(MONTH FROM hire_date) IN (1, 2, 3);

-- Q190 [Medium] Show the hire quarter (1 to 4) of every employee.
SELECT first_name, hire_date, CEIL(EXTRACT(MONTH FROM hire_date) / 3.0) AS hire_quarter
FROM employees;

-- Q191 [Medium] Calculate each employee's completed years of service as of the year 2024 (2024 minus hire year).
SELECT first_name, hire_date, 2024 - EXTRACT(YEAR FROM hire_date) AS years_of_service
FROM employees
ORDER BY years_of_service DESC;

-- Q192 [Medium] Show each order date and the date 30 days later (an expected payment date).
SELECT order_id, order_date, order_date + INTERVAL 30 DAY AS payment_due
FROM orders;

-- Q193 [Medium] Count the orders placed in each quarter of 2023.
SELECT CEIL(EXTRACT(MONTH FROM order_date) / 3.0) AS quarter_no, COUNT(*) AS orders_count
FROM orders
WHERE EXTRACT(YEAR FROM order_date) = 2023
GROUP BY CEIL(EXTRACT(MONTH FROM order_date) / 3.0)
ORDER BY quarter_no;


-- ====================================================================================
--  SECTION 8: SET OPERATIONS, DUPLICATES AND DATA QUALITY
-- ====================================================================================

-- Q194 [Easy] Combine the customer cities and department locations into one list without duplicates (UNION).
SELECT city AS place
FROM customers
UNION SELECT location
FROM departments
ORDER BY place;

-- Q195 [Easy] Combine the customer cities and department locations keeping duplicates (UNION ALL) and count them.
SELECT COUNT(*) AS total_rows
FROM (SELECT city AS place
    FROM customers
    UNION ALL SELECT location
    FROM departments) t;

-- Q196 [Medium] Find cities that have both a customer and a department office (INTERSECT).
SELECT city AS place
FROM customers
INTERSECT SELECT location
FROM departments
ORDER BY place;

-- Q197 [Medium] Find department locations where there is no customer (EXCEPT).
SELECT location AS place
FROM departments
EXCEPT SELECT city
FROM customers
ORDER BY place;

-- Q198 [Medium] Find employees who work on both project 101 and project 103.
SELECT emp_id
FROM assignments
WHERE project_id = 101
INTERSECT SELECT emp_id
FROM assignments
WHERE project_id = 103
ORDER BY emp_id;

-- Q199 [Medium] Find first names that appear more than once in the employees table.
SELECT first_name, COUNT(*) AS occurrences
FROM employees
GROUP BY first_name
HAVING COUNT(*) > 1;

-- Q200 [Medium] Find salary values that are shared by more than one employee.
SELECT salary, COUNT(*) AS employees_with_salary
FROM employees
GROUP BY salary
HAVING COUNT(*) > 1;

-- Q201 [Medium] Check for duplicate email addresses in the employees table (an empty result means the data is clean).
SELECT email, COUNT(*) AS occurrences
FROM employees
GROUP BY email
HAVING COUNT(*) > 1;

-- Q202 [Hard] Identify the duplicate rows you would delete if only the earliest-hired employee per first name were kept.
SELECT emp_id, first_name, hire_date
FROM (SELECT emp_id, first_name, hire_date, ROW_NUMBER() OVER (PARTITION BY first_name ORDER BY hire_date, emp_id) AS rn
    FROM employees) t
WHERE rn > 1;

-- Q203 [Medium] List pairs of employees who earn exactly the same salary (each pair once).
SELECT a.first_name AS emp1, b.first_name AS emp2, a.salary
FROM employees a
JOIN employees b ON a.salary = b.salary AND a.emp_id < b.emp_id;

-- Q204 [Medium] Count the NULL values in each nullable column of the employees table.
SELECT SUM(CASE WHEN commission IS NULL THEN 1 ELSE 0 END) AS null_commission, SUM(CASE WHEN manager_id IS NULL THEN 1 ELSE 0 END) AS null_manager, SUM(CASE WHEN dept_id IS NULL THEN 1 ELSE 0 END) AS null_dept
FROM employees;

-- Q205 [Medium] Find assignments that refer to an employee who does not exist (orphan check; an empty result means the data is consistent).
SELECT a.emp_id, a.project_id
FROM assignments a
LEFT JOIN employees e ON a.emp_id = e.emp_id
WHERE e.emp_id IS NULL;

-- Q206 [Medium] Find pairs of customers who live in the same city (each pair once).
SELECT a.customer_name AS customer1, b.customer_name AS customer2, a.city
FROM customers a
JOIN customers b ON a.city = b.city AND a.customer_id < b.customer_id
ORDER BY a.city;

-- Q207 [Easy] List products that are out of stock or have fewer than 20 units left.
SELECT product_name, stock
FROM products
WHERE stock < 20
ORDER BY stock;


-- ====================================================================================
--  SECTION 9: INTERVIEW CLASSICS
-- ====================================================================================

-- Q208 [Medium] Find the third highest distinct salary using LIMIT and OFFSET.
SELECT DISTINCT salary
FROM employees
ORDER BY salary DESC
LIMIT 1 OFFSET 2;

-- Q209 [Medium] Find the third highest salary using DENSE_RANK.
SELECT DISTINCT salary
FROM (SELECT salary, DENSE_RANK() OVER (ORDER BY salary DESC) AS rnk
    FROM employees) t
WHERE rnk = 3;

-- Q210 [Medium] Find the employees who earn the second highest salary in the company.
SELECT first_name, salary
FROM employees
WHERE salary = (SELECT DISTINCT salary
    FROM employees
    ORDER BY salary DESC
    LIMIT 1 OFFSET 1);

-- Q211 [Hard] Find the second highest salary in each department.
SELECT dept_id, salary
FROM (SELECT dept_id, salary, DENSE_RANK() OVER (PARTITION BY dept_id ORDER BY salary DESC) AS rnk
    FROM employees
    WHERE dept_id IS NOT NULL) t
WHERE rnk = 2
GROUP BY dept_id, salary;

-- Q212 [Hard] Find the median salary of all employees.
SELECT AVG(salary) AS median_salary
FROM (SELECT salary, ROW_NUMBER() OVER (ORDER BY salary) AS rn, COUNT(*) OVER () AS cnt
    FROM employees) t
WHERE rn IN (FLOOR((cnt + 1) / 2.0), FLOOR((cnt + 2) / 2.0));

-- Q213 [Hard] Find the most common job title (the mode), including ties.
SELECT job_title, COUNT(*) AS cnt
FROM employees
GROUP BY job_title
HAVING COUNT(*) = (SELECT MAX(c)
    FROM (SELECT COUNT(*) AS c
        FROM employees
        GROUP BY job_title) t);

-- Q214 [Hard] Find each user's login streak groups using the gaps-and-islands technique.
SELECT user_id, MIN(login_date) AS streak_start, MAX(login_date) AS streak_end, COUNT(*) AS streak_days
FROM (SELECT user_id, login_date, login_date - INTERVAL (rn) DAY AS grp
    FROM (SELECT user_id, login_date, ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY login_date) AS rn
        FROM login_activity) r) t
GROUP BY user_id, grp
ORDER BY user_id, streak_start;

-- Q215 [Hard] Find the longest consecutive-day login streak of each user.
WITH numbered AS (SELECT user_id, login_date, ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY login_date) AS rn
    FROM login_activity), streaks AS (SELECT user_id, COUNT(*) AS streak_days
    FROM (SELECT user_id, login_date - INTERVAL (rn) DAY AS grp
        FROM numbered) t
    GROUP BY user_id, grp) SELECT user_id, MAX(streak_days) AS longest_streak
FROM streaks
GROUP BY user_id
ORDER BY user_id;

-- Q216 [Hard] Find users who logged in on at least three consecutive days.
SELECT DISTINCT user_id
FROM (SELECT user_id, login_date - INTERVAL (rn) DAY AS grp
    FROM (SELECT user_id, login_date, ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY login_date) AS rn
        FROM login_activity) r) t
GROUP BY user_id, grp
HAVING COUNT(*) >= 3
ORDER BY user_id;

-- Q217 [Hard] Pivot the marks table so each subject becomes a column (one row per student).
SELECT s.student_name, MAX(CASE WHEN m.subject = 'Maths' THEN m.score END) AS maths, MAX(CASE WHEN m.subject = 'Physics' THEN m.score END) AS physics, MAX(CASE WHEN m.subject = 'Chemistry' THEN m.score END) AS chemistry
FROM students s
JOIN marks m ON s.student_id = m.student_id
GROUP BY s.student_id, s.student_name
ORDER BY s.student_id;

-- Q218 [Hard] Pivot the employee count by department into columns (Engineering, Sales, HR, Finance, Marketing).
SELECT SUM(CASE WHEN dept_id = 1 THEN 1 ELSE 0 END) AS engineering, SUM(CASE WHEN dept_id = 2 THEN 1 ELSE 0 END) AS sales, SUM(CASE WHEN dept_id = 3 THEN 1 ELSE 0 END) AS hr, SUM(CASE WHEN dept_id = 4 THEN 1 ELSE 0 END) AS finance, SUM(CASE WHEN dept_id = 5 THEN 1 ELSE 0 END) AS marketing
FROM employees;

-- Q219 [Hard] Unpivot salary and commission into rows of (employee, pay_type, amount) using UNION ALL.
SELECT first_name, 'salary' AS pay_type, salary AS amount
FROM employees
UNION ALL SELECT first_name, 'commission', commission
FROM employees
WHERE commission IS NOT NULL
ORDER BY first_name, pay_type;

-- Q220 [Hard] Find students who scored below 50 in at least one subject and show the subject.
SELECT s.student_name, m.subject, m.score
FROM students s
JOIN marks m ON s.student_id = m.student_id
WHERE m.score < 50;

-- Q221 [Hard] Find students who have marks recorded for fewer than three subjects.
SELECT s.student_name, COUNT(m.subject) AS subjects_taken
FROM students s
LEFT JOIN marks m ON s.student_id = m.student_id
GROUP BY s.student_id, s.student_name
HAVING COUNT(m.subject) < 3;

-- Q222 [Hard] Find customers who placed orders in both 2023 and 2024.
SELECT c.customer_name
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(DISTINCT EXTRACT(YEAR FROM o.order_date)) = 2;

-- Q223 [Hard] Find the pairs of products that were most often bought together in the same order.
SELECT a.product_id AS product1, b.product_id AS product2, COUNT(*) AS times_together
FROM order_items a
JOIN order_items b ON a.order_id = b.order_id AND a.product_id < b.product_id
GROUP BY a.product_id, b.product_id
ORDER BY times_together DESC, product1, product2
LIMIT 5;

-- Q224 [Hard] Show each category's share of total revenue as a percentage (cancelled orders excluded).
SELECT p.category, ROUND(SUM(oi.quantity * p.price * (1 - oi.discount / 100.0)), 2) AS revenue, ROUND(100.0 * SUM(oi.quantity * p.price * (1 - oi.discount / 100.0)) / SUM(SUM(oi.quantity * p.price * (1 - oi.discount / 100.0))) OVER (), 2) AS pct_of_total
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.status <> 'Cancelled'
GROUP BY p.category
ORDER BY revenue DESC;

-- Q225 [Hard] Compare revenue of 2024 against 2023 (year-over-year) with the growth percentage.
WITH yearly AS (SELECT EXTRACT(YEAR FROM o.order_date) AS yr, SUM(oi.quantity * p.price * (1 - oi.discount / 100.0)) AS revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE o.status <> 'Cancelled'
    GROUP BY EXTRACT(YEAR FROM o.order_date)) SELECT yr, ROUND(revenue, 2) AS revenue, ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY yr)) / LAG(revenue) OVER (ORDER BY yr), 2) AS yoy_growth_pct
FROM yearly
ORDER BY yr;

-- Q226 [Hard] Find the best-selling product (by quantity) in each category.
SELECT category, product_name, total_qty
FROM (SELECT p.category, p.product_name, SUM(oi.quantity) AS total_qty, RANK() OVER (PARTITION BY p.category ORDER BY SUM(oi.quantity) DESC) AS rnk
    FROM order_items oi
    JOIN products p ON oi.product_id = p.product_id
    GROUP BY p.category, p.product_name) t
WHERE rnk = 1
ORDER BY category;

-- Q227 [Medium] Calculate the percentage of orders that were cancelled.
SELECT ROUND(100.0 * SUM(CASE WHEN status = 'Cancelled' THEN 1 ELSE 0 END) / COUNT(*), 2) AS cancelled_pct
FROM orders;

-- Q228 [Medium] Find the average order value for each customer city (cancelled orders excluded).
SELECT c.city, ROUND(AVG(t.order_value), 2) AS avg_order_value
FROM customers c
JOIN (SELECT o.order_id, o.customer_id, SUM(oi.quantity * p.price * (1 - oi.discount / 100.0)) AS order_value
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE o.status <> 'Cancelled'
    GROUP BY o.order_id, o.customer_id) t ON c.customer_id = t.customer_id
GROUP BY c.city
ORDER BY avg_order_value DESC;

-- Q229 [Medium] Find the gap between the highest and lowest salary in each department.
SELECT dept_id, MAX(salary) - MIN(salary) AS salary_gap
FROM employees
WHERE dept_id IS NOT NULL
GROUP BY dept_id
ORDER BY salary_gap DESC;

-- Q230 [Hard] Find employees whose salary is in the top 20 percent of the company using PERCENT_RANK.
SELECT first_name, salary
FROM (SELECT first_name, salary, PERCENT_RANK() OVER (ORDER BY salary) AS pr
    FROM employees) t
WHERE pr >= 0.8
ORDER BY salary DESC;

-- Q231 [Hard] Find the missing emp_id values between 1 and 25 using a recursive number series.
WITH RECURSIVE ids AS (SELECT 1 AS n
    UNION ALL SELECT n + 1
    FROM ids
    WHERE n < 25) SELECT ids.n AS missing_emp_id
FROM ids
LEFT JOIN employees e ON e.emp_id = ids.n
WHERE e.emp_id IS NULL;

-- Q232 [Hard] Show the top three earners of each department without window functions (correlated count).
SELECT e.dept_id, e.first_name, e.salary
FROM employees e
WHERE e.dept_id IS NOT NULL AND (SELECT COUNT(DISTINCT x.salary)
    FROM employees x
    WHERE x.dept_id = e.dept_id AND x.salary > e.salary) < 3
ORDER BY e.dept_id, e.salary DESC;

-- Q233 [Hard] Find students whose total score equals another student's total score.
SELECT a.student_id, a.total
FROM (SELECT student_id, SUM(score) AS total
    FROM marks
    GROUP BY student_id) a
WHERE EXISTS (SELECT 1
    FROM (SELECT student_id, SUM(score) AS total
        FROM marks
        GROUP BY student_id) b
    WHERE b.total = a.total AND b.student_id <> a.student_id);

-- Q234 [Medium] List each department's employee names in a single comma-separated column using GROUP_CONCAT.
SELECT dept_id, GROUP_CONCAT(first_name) AS employees
FROM employees
WHERE dept_id IS NOT NULL
GROUP BY dept_id
ORDER BY dept_id;


-- ====================================================================================
--  SECTION 10: DDL, DML, VIEWS, INDEXES AND TRANSACTIONS
-- ====================================================================================

-- Q235 [Easy] Create a backup copy of the employees table using CREATE TABLE AS SELECT.
CREATE TABLE emp_backup AS SELECT *
FROM employees;

-- Q236 [Medium] Create a feedback table with a primary key, a foreign key to customers and a CHECK constraint on rating (1 to 5).
CREATE TABLE feedback (feedback_id INT PRIMARY KEY, customer_id INT NOT NULL, rating INT CHECK (rating BETWEEN 1 AND 5), comments VARCHAR(200), FOREIGN KEY (customer_id) REFERENCES customers(customer_id));

-- Q237 [Easy] Insert three rows into the feedback table with one INSERT statement.
INSERT INTO feedback (feedback_id, customer_id, rating, comments) VALUES (1, 1, 5, 'Excellent service'), (2, 2, 4, 'Good packaging'), (3, 4, 2, 'Late delivery');

-- Q238 [Medium] Insert into feedback a row for every customer who has placed an order but has no feedback yet (INSERT ... SELECT).
INSERT INTO feedback (feedback_id, customer_id, rating, comments) SELECT 100 + c.customer_id, c.customer_id, 3, 'Auto-added'
FROM customers c
WHERE EXISTS (SELECT 1
    FROM orders o
    WHERE o.customer_id = c.customer_id) AND NOT EXISTS (SELECT 1
    FROM feedback f
    WHERE f.customer_id = c.customer_id);

-- Q239 [Easy] Give a 10 percent salary hike to all Sales employees in the backup table.
UPDATE emp_backup SET salary = salary * 1.10
WHERE dept_id = 2;

-- Q240 [Medium] Update the backup table so that salaries below 60000 get a 15 percent raise and the rest get 5 percent (CASE in UPDATE).
UPDATE emp_backup SET salary = CASE WHEN salary < 60000 THEN salary * 1.15 ELSE salary * 1.05 END;

-- Q241 [Easy] Delete employees from the backup table who have no department.
DELETE
FROM emp_backup
WHERE dept_id IS NULL;

-- Q242 [Medium] Delete from the backup table all employees who are not assigned to any project (DELETE with subquery).
DELETE
FROM emp_backup
WHERE emp_id NOT IN (SELECT emp_id
    FROM assignments);

-- Q243 [Easy] Add a column called bonus to the backup table.
ALTER TABLE emp_backup ADD COLUMN bonus DECIMAL(10,2);

-- Q244 [Easy] Drop the bonus column from the backup table.
ALTER TABLE emp_backup DROP COLUMN bonus;

-- Q245 [Medium] Create a view that shows each department with its headcount and average salary, then query it.
CREATE VIEW dept_summary AS SELECT d.dept_name, COUNT(e.emp_id) AS headcount, ROUND(AVG(e.salary), 2) AS avg_salary
FROM departments d
LEFT JOIN employees e ON d.dept_id = e.dept_id
GROUP BY d.dept_name;
SELECT *
FROM dept_summary
ORDER BY headcount DESC;

-- Q246 [Easy] Create an index on employees(dept_id) to speed up department look-ups.
CREATE INDEX idx_emp_dept ON employees (dept_id);

-- Q247 [Medium] Use a transaction to raise Sales salaries by 5 percent and then undo the change with ROLLBACK.
BEGIN;
UPDATE emp_backup SET salary = salary * 1.05
WHERE dept_id = 2;
ROLLBACK;

-- Q248 [Medium] Use a transaction to delete interns from the backup table and make the change permanent with COMMIT.
BEGIN;
DELETE
FROM emp_backup
WHERE job_title = 'Intern';
COMMIT;

-- Q249 [Medium] Show the execution plan of a query that finds employees of department 2.
EXPLAIN SELECT *
FROM employees
WHERE dept_id = 2;

-- Q250 [Easy] Clean up: delete all rows from the backup table, then drop the backup table and the feedback table.
DELETE
FROM emp_backup;
DROP TABLE emp_backup;
DROP TABLE feedback;

