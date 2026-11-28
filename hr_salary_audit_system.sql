-- Task Grand — HR Audit Automation System
DROP TABLE IF EXISTS audit;
CREATE TABLE Audit (
    Audit_ID INT auto_increment PRIMARY KEY,
    Employee_ID INT,
    Old_Salary INT,
    New_Salary INT,
    Change_Date DATE,
    Change_Type VARCHAR(100)
);

DROP TRIGGER IF EXISTS updatedSalary;
DELIMITER $$
CREATE TRIGGER updatedSalary
	AFTER UPDATE ON salaries
    FOR EACH ROW
BEGIN
	IF OLD.salary <> NEW.salary THEN 
    INSERT INTO audit(Employee_ID,Old_Salary,New_Salary,Change_Date,Change_Type)
	VALUES (NEW.emp_no,OLD.salary,NEW.salary,current_date(),
    CASE 
		WHEN NEW.salary > OLD.salary THEN 'Increase'
		ELSE
			'Decrease'
	END);
    END IF;
END $$
DELIMITER ;

-- Analyses of audit table

SELECT DISTINCT
Employee_ID,
dept_name,
COUNT(Audit_ID) OVER(PARTITION BY Employee_ID) AS num_salary_changes,
FIRST_VALUE(Old_Salary) OVER (
        PARTITION BY Employee_ID 
        ORDER BY Audit_ID ASC
    ) AS oldest_salary,
LAST_VALUE(New_Salary) OVER (
        PARTITION BY Employee_ID 
        ORDER BY Audit_ID ASC
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    ) AS latest_salary,
SUM(New_Salary - Old_Salary) OVER(PARTITION BY Employee_ID) AS Total_Salary_Change
FROM audit
JOIN dept_emp
	ON audit.Employee_ID = dept_emp.emp_no AND dept_emp.to_date = '9999-01-01'
JOIN departments
	ON departments.dept_no = dept_emp.dept_no
;



-- Top Salary Department
WITH cte1 AS(
SELECT 
dept_name,
Employee_ID,
LAST_VALUE(New_Salary) OVER (PARTITION BY Employee_ID ORDER BY Audit_ID ASC ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) - 
FIRST_VALUE(Old_Salary) OVER(PARTITION BY Employee_ID ORDER BY Audit_ID ) AS Salary_Increase
FROM audit
LEFT JOIN dept_emp
ON audit.Employee_ID = dept_emp.emp_no AND dept_emp.to_date = '9999-01-01'
LEFT JOIN departments
ON dept_emp.dept_no = departments.dept_no 
),cte2 AS
(SELECT
*,
DENSE_RANK() OVER(PARTITION BY dept_name ORDER BY Salary_Increase DESC) AS ranking
FROM cte1)
SELECT DISTINCT
*
FROM cte2
WHERE ranking = 1;



SELECT *
FROM audit;

