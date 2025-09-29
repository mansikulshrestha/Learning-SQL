
-- STORED PROCEDURES

-- IN parameter example: procedure to update salary of an employee
DELIMITER //
CREATE PROCEDURE update_sal(IN var_name VARCHAR(20), IN new_sal INT)
BEGIN
    UPDATE emp_details
    SET salary = new_sal 
    WHERE emp_name = var_name;
END//
DELIMITER ;

-- OUT parameter example: procedure to count number of women in a table
DELIMITER //
CREATE PROCEDURE women_count(OUT num INT)
BEGIN
    SELECT COUNT(*)
    INTO num
    FROM empl_table
    WHERE gender = "Female";
END//
DELIMITER ;

-- Calling the procedure with OUT parameter
CALL women_count(@female_count);
SELECT @female_count;


-- TRIGGERS

-- BEFORE Trigger: Prevent negative salary insertion
DELIMITER //
CREATE TRIGGER check_sal
BEFORE INSERT ON empl
FOR EACH ROW
BEGIN
    IF NEW.salary < 0 THEN 
        SET NEW.salary = 0;
    END IF;
END//
DELIMITER ;

-- VIEWS


-- Simple view creation
CREATE VIEW cust_details AS
SELECT names, age, city
FROM customers;

-- View creation using JOIN
CREATE VIEW prod_descriptions AS
SELECT p.prod_name, d.prod_expiry, d.prod_manu
FROM prods AS p
INNER JOIN prod_description AS d 
   ON p.prod_id = d.prod_id;

-- Rename a view
RENAME TABLE prod_descriptions TO details;

-- Display all views
SHOW FULL TABLES
WHERE TABLE_TYPE = 'VIEW';

-- Drop a view
DROP VIEW details;



-- WINDOW FUNCTIONS

-- 1. Aggregation with window functions
-- Partition by department → calculates total and average marks for each department
SELECT name, age, class,
       SUM(marks) OVER (PARTITION BY department) AS total_marks,
       AVG(marks) OVER (PARTITION BY department) AS avg_marks
FROM students;

-- 2. FIRST_VALUE() & LAST_VALUE()
-- Remember: LAST_VALUE needs explicit frame ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
SELECT class, name_id, marks,
       FIRST_VALUE(marks) OVER (PARTITION BY department ORDER BY marks DESC) AS topper,
       LAST_VALUE(marks)  OVER (PARTITION BY department ORDER BY marks DESC 
                                ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS lowest
FROM students;

-- 3. LEAD() and LAG() → Access next and previous row values
SELECT employee_name,
       salary,
       LEAD(salary) OVER (ORDER BY salary) AS next_salary,
       LAG(salary) OVER (ORDER BY salary) AS prev_salary
FROM employees;

-- 4. ROW_NUMBER() → Assigns a unique sequential number
SELECT employee_name,
       salary,
       ROW_NUMBER() OVER (ORDER BY salary DESC) AS row_num
FROM employees;

-- 5. RANK() → Gives rank with gaps in case of ties
SELECT employee_name,
       salary,
       RANK() OVER (ORDER BY salary DESC) AS salary_rank
FROM employees;

-- 6. DENSE_RANK() → Gives rank without gaps
SELECT employee_name,
       salary,
       DENSE_RANK() OVER (ORDER BY salary DESC) AS salary_dense_rank
FROM employees;

-- 7. NTILE(n) → Divides rows into equal buckets
-- Example: divide salaries into 4 quartiles
SELECT employee_name,
       salary,
       NTILE(4) OVER (ORDER BY salary DESC) AS quartile
FROM employees;


