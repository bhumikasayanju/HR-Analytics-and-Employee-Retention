-- Question 1: Find the total number of employees
SELECT COUNT(*) AS total_employees
FROM dim_employee;


-- Question 2: Count employees department-wise
SELECT
    department,
    COUNT(*) AS total_employees
FROM dim_employee
GROUP BY department
ORDER BY total_employees DESC;

-- Question 3: Calculate the overall attrition rate

SELECT
    COUNT(*) AS total_employees,
    SUM(attrition_flag) AS employees_left,
    ROUND(
        SUM(attrition_flag) * 100.0 / COUNT(*), 2
    ) AS attrition_rate
FROM fact_employee;

-- Question 4: Calculate employees who left in each department

SELECT
    e.department,
    COUNT(*) AS employees_left
FROM dim_employee e
JOIN fact_employee f
    ON e.employee_id = f.employee_id
WHERE f.attrition_flag = 1
GROUP BY e.department
ORDER BY employees_left DESC;

-- Question 5: Calculate department-wise attrition rate

SELECT
    e.department,
    COUNT(*) AS total_employees,
    SUM(f.attrition_flag) AS employees_left,
    ROUND(
        SUM(f.attrition_flag) * 100.0 / COUNT(*), 2
    ) AS attrition_rate
FROM dim_employee e
JOIN fact_employee f
    ON e.employee_id = f.employee_id
GROUP BY e.department
ORDER BY attrition_rate DESC;

-- Question 6: Compare attrition between genders

SELECT
    e.gender,
    COUNT(*) AS total_employees,
    SUM(f.attrition_flag) AS employees_left,
    ROUND(
        SUM(f.attrition_flag) * 100.0 / COUNT(*), 2
    ) AS attrition_rate
FROM dim_employee e
JOIN fact_employee f
    ON e.employee_id = f.employee_id
GROUP BY e.gender
ORDER BY attrition_rate DESC;

-- Question 7: Calculate attrition by job role

SELECT
    e.job_role,
    COUNT(*) AS total_employees,
    SUM(f.attrition_flag) AS employees_left,
    ROUND(
        SUM(f.attrition_flag) * 100.0 / COUNT(*), 2
    ) AS attrition_rate
FROM dim_employee e
JOIN fact_employee f
    ON e.employee_id = f.employee_id
GROUP BY e.job_role
ORDER BY attrition_rate DESC;

-- Question 8: Analyze attrition by age group

SELECT
    CASE
        WHEN e.age < 25 THEN 'Below 25'
        WHEN e.age BETWEEN 25 AND 35 THEN '25-35'
        WHEN e.age BETWEEN 36 AND 45 THEN '36-45'
        WHEN e.age BETWEEN 46 AND 55 THEN '46-55'
        ELSE 'Above 55'
    END AS age_group,
    COUNT(*) AS total_employees,
    SUM(f.attrition_flag) AS employees_left,
    ROUND(
        SUM(f.attrition_flag) * 100.0 / COUNT(*), 2
    ) AS attrition_rate
FROM dim_employee e
JOIN fact_employee f
    ON e.employee_id = f.employee_id
GROUP BY age_group
ORDER BY attrition_rate DESC;

-- Question 9: Analyze attrition by education level

SELECT
    e.education,
    COUNT(*) AS total_employees,
    SUM(f.attrition_flag) AS employees_left,
    ROUND(
        SUM(f.attrition_flag) * 100.0 / COUNT(*), 2
    ) AS attrition_rate
FROM dim_employee e
JOIN fact_employee f
    ON e.employee_id = f.employee_id
GROUP BY e.education
ORDER BY attrition_rate DESC;

-- Question 10: Calculate average salary in each department

SELECT
    e.department,
    ROUND(AVG(f.salary), 2) AS average_salary
FROM dim_employee e
JOIN fact_employee f
    ON e.employee_id = f.employee_id
GROUP BY e.department
ORDER BY average_salary DESC;


-- Question 11: Compare average salary by attrition status

SELECT
    CASE
        WHEN attrition_flag = 1 THEN 'Left'
        ELSE 'Stayed'
    END AS employee_status,
    ROUND(AVG(salary), 2) AS average_salary
FROM fact_employee
GROUP BY attrition_flag;


-- Question 12: Analyze attrition by performance score

SELECT
    performance_score,
    COUNT(*) AS total_employees,
    SUM(attrition_flag) AS employees_left,
    ROUND(
        SUM(attrition_flag) * 100.0 / COUNT(*), 2
    ) AS attrition_rate
FROM fact_employee
GROUP BY performance_score
ORDER BY performance_score;

-- Question 13: Count completed and incomplete training records

SELECT
    completion_status,
    COUNT(*) AS total_records
FROM fact_training
GROUP BY completion_status;

-- Question 14: Calculate completion rate by training program

SELECT
    t.training_name,
    COUNT(*) AS total_records,
    SUM(
        CASE
            WHEN ft.completion_status = 'Completed' THEN 1
            ELSE 0
        END
    ) AS completed_records,
    ROUND(
        SUM(
            CASE
                WHEN ft.completion_status = 'Completed' THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*), 2
    ) AS completion_rate
FROM fact_training ft
JOIN dim_training t
    ON ft.training_id = t.training_id
GROUP BY t.training_name
ORDER BY completion_rate DESC;

-- Question 15: Calculate training completion rate by department

SELECT
    e.department,
    COUNT(*) AS total_training_records,
    SUM(
        CASE WHEN ft.completion_status = 'Completed'
        THEN 1 ELSE 0 END
    ) AS completed_records,
    ROUND(
        SUM(
            CASE WHEN ft.completion_status = 'Completed'
            THEN 1 ELSE 0 END
        ) * 100.0 / COUNT(*), 2
    ) AS completion_rate
FROM fact_training ft
JOIN dim_employee e
    ON ft.employee_id = e.employee_id
GROUP BY e.department
ORDER BY completion_rate DESC;

-- Question 16: Compare training completion by employee attrition status

SELECT
    CASE
        WHEN f.attrition_flag = 1 THEN 'Left'
        ELSE 'Stayed'
    END AS employee_status,
    COUNT(*) AS total_training_records,
    SUM(
        CASE
            WHEN t.completion_status = 'Completed' THEN 1
            ELSE 0
        END
    ) AS completed_records,
    ROUND(
        SUM(
            CASE
                WHEN t.completion_status = 'Completed' THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*), 2
    ) AS completion_rate
FROM fact_training t
JOIN fact_employee f
    ON t.employee_id = f.employee_id
GROUP BY f.attrition_flag;

-- Question 17: Compare attrition and training completion by department

SELECT
    e.department,
    ROUND(
        SUM(f.attrition_flag) * 100.0 / COUNT(DISTINCT e.employee_id), 2
    ) AS attrition_rate,
    ROUND(
        SUM(
            CASE WHEN t.completion_status = 'Completed'
            THEN 1 ELSE 0 END
        ) * 100.0 / COUNT(t.employee_id), 2
    ) AS training_completion_rate
FROM dim_employee e
JOIN fact_employee f
    ON e.employee_id = f.employee_id
JOIN fact_training t
    ON e.employee_id = t.employee_id
GROUP BY e.department
ORDER BY attrition_rate DESC;

-- Question 18: Count training records for each employee

SELECT
    employee_id,
    COUNT(*) AS total_training_records,
    SUM(
        CASE
            WHEN completion_status = 'Completed' THEN 1
            ELSE 0
        END
    ) AS completed_records
FROM fact_training
GROUP BY employee_id
ORDER BY total_training_records DESC
LIMIT 10;

-- Question 19: Calculate employee tenure in years

SELECT
    employee_id,
    hire_date,
    ROUND(
        (CURRENT_DATE - hire_date::date) / 365.25, 2
    ) AS tenure_years
FROM fact_employee
ORDER BY tenure_years DESC
LIMIT 10;

-- Question 20: Compare average tenure by attrition status

SELECT
    CASE
        WHEN attrition_flag = 1 THEN 'Left'
        ELSE 'Stayed'
    END AS employee_status,
    ROUND(
        AVG(CURRENT_DATE - hire_date::date) / 365.25, 2
    ) AS average_tenure_years
FROM fact_employee
GROUP BY attrition_flag;

-- Question 21: Compare average salary of employees who left by department

SELECT
    e.department,
    COUNT(*) AS employees_left,
    ROUND(AVG(f.salary), 2) AS average_salary
FROM dim_employee e
JOIN fact_employee f
    ON e.employee_id = f.employee_id
WHERE f.attrition_flag = 1
GROUP BY e.department
ORDER BY average_salary DESC;


-- Question 22: Count employees by department and job role

SELECT
    department,
    job_role,
    COUNT(*) AS total_employees
FROM dim_employee
GROUP BY department, job_role
ORDER BY department, total_employees DESC;

-- Question 23: Calculate average performance score by department

SELECT
    e.department,
    ROUND(AVG(f.performance_score), 2) AS average_performance
FROM dim_employee e
JOIN fact_employee f
    ON e.employee_id = f.employee_id
GROUP BY e.department
ORDER BY average_performance DESC;


-- Question 24: Calculate average salary by education level

SELECT
    e.education,
    ROUND(AVG(f.salary), 2) AS average_salary
FROM dim_employee e
JOIN fact_employee f
    ON e.employee_id = f.employee_id
GROUP BY e.education
ORDER BY average_salary DESC;

-- Question 25: Analyze overall salary distribution

SELECT
    ROUND(AVG(salary), 2) AS average_salary,
    MIN(salary) AS minimum_salary,
    MAX(salary) AS maximum_salary
FROM fact_employee;

-- Question 26: Compare average salary by age group

SELECT
    CASE
        WHEN e.age < 25 THEN 'Below 25'
        WHEN e.age BETWEEN 25 AND 35 THEN '25-35'
        WHEN e.age BETWEEN 36 AND 45 THEN '36-45'
        WHEN e.age BETWEEN 46 AND 55 THEN '46-55'
        ELSE 'Above 55'
    END AS age_group,
    ROUND(AVG(f.salary), 2) AS average_salary
FROM dim_employee e
JOIN fact_employee f
    ON e.employee_id = f.employee_id
GROUP BY age_group
ORDER BY average_salary DESC;

-- Question 27: Analyze attrition across salary groups

SELECT
    CASE
        WHEN salary < 500000 THEN 'Below 500K'
        WHEN salary BETWEEN 500000 AND 800000 THEN '500K-800K'
        WHEN salary BETWEEN 800001 AND 1000000 THEN '800K-1M'
        ELSE 'Above 1M'
    END AS salary_group,
    COUNT(*) AS total_employees,
    SUM(attrition_flag) AS employees_left,
    ROUND(
        SUM(attrition_flag) * 100.0 / COUNT(*), 2
    ) AS attrition_rate
FROM fact_employee
GROUP BY salary_group
ORDER BY attrition_rate DESC;

-- Question 28: Count employees hired each year

SELECT
    EXTRACT(YEAR FROM hire_date) AS hire_year,
    COUNT(*) AS total_hires
FROM fact_employee
GROUP BY hire_year
ORDER BY hire_year;

-- Question 29: Compare average performance by education

SELECT
    e.education,
    ROUND(AVG(f.performance_score), 2) AS average_performance
FROM dim_employee e
JOIN fact_employee f
    ON e.employee_id = f.employee_id
GROUP BY e.education
ORDER BY average_performance DESC;

-- Question 30: Calculate average employee age by department

SELECT
    department,
    ROUND(AVG(age), 2) AS average_age
FROM dim_employee
GROUP BY department
ORDER BY average_age DESC;


-- Question 31: Attrition rate among employees under 35 by department

SELECT
    e.department,
    COUNT(*) AS total_employees,
    SUM(f.attrition_flag) AS employees_left,
    ROUND(AVG(f.attrition_flag) * 100, 2) AS attrition_rate
FROM dim_employee e
JOIN fact_employee f
    ON e.employee_id = f.employee_id
WHERE e.age < 35
GROUP BY e.department
ORDER BY attrition_rate DESC;

-- Question 32: Average salary by job role

SELECT
    e.job_role,
    ROUND(AVG(f.salary), 2) AS average_salary
FROM dim_employee e
JOIN fact_employee f
    ON e.employee_id = f.employee_id
GROUP BY e.job_role
ORDER BY average_salary DESC;

-- Question 33: Average performance of employees who left by department

SELECT
    e.department,
    ROUND(AVG(f.performance_score), 2) AS average_performance,
    COUNT(*) AS employees_left
FROM dim_employee e
JOIN fact_employee f
    ON e.employee_id = f.employee_id
WHERE f.attrition_flag = 1
GROUP BY e.department
ORDER BY average_performance DESC;

-- Question 34: Attrition rate by gender and department

SELECT
    e.gender,
    e.department,
    COUNT(*) AS total_employees,
    SUM(f.attrition_flag) AS employees_left,
    ROUND(AVG(f.attrition_flag) * 100, 2) AS attrition_rate
FROM dim_employee e
JOIN fact_employee f
    ON e.employee_id = f.employee_id
GROUP BY e.gender, e.department
ORDER BY attrition_rate DESC;

-- Question 35: Average employee-level training completion by attrition

WITH employee_training AS (
    SELECT
        employee_id,
        COUNT(*) AS total_training,
        COUNT(*) FILTER (
            WHERE completion_status = 'Completed'
        ) AS completed_training
    FROM fact_training
    GROUP BY employee_id
)

SELECT
    CASE
        WHEN f.attrition_flag = 1 THEN 'Left'
        ELSE 'Stayed'
    END AS employee_status,
    COUNT(*) AS total_employees,
    ROUND(
        AVG(
            completed_training::NUMERIC
            / NULLIF(total_training, 0)
        ) * 100,
        2
    ) AS average_completion_rate
FROM employee_training t
JOIN fact_employee f
    ON t.employee_id = f.employee_id
GROUP BY f.attrition_flag
ORDER BY f.attrition_flag;



