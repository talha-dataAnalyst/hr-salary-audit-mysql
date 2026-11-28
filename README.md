# HR Salary Audit & Payroll Integrity System (MySQL)

## 📌 Project Overview
An automated database auditing solution designed to maintain payroll integrity by tracking every employee salary modification in real time. Using MySQL triggers and analytical window functions, this system prevents unauthorized or untracked compensation changes and generates instant audit reports.

## 🛠️ Tools & SQL Concepts Used
* **Database:** MySQL
* **Automation:** `AFTER UPDATE` Triggers (`OLD` & `NEW` row references), Conditional `CASE` logic
* **Analytics:** Window Functions (`FIRST_VALUE`, `LAST_VALUE`, `COUNT`, `MAX` with `OVER` & `PARTITION BY`)
* **Schema Design:** Dedicated `Audit` logging table with auto-increment primary keys and timestamps

## ⚙️ How It Works
1. **Audit Log Table (`Audit`):** Captures `Employee_ID`, `Old_Salary`, `New_Salary`, `Change_Date`, and `Change_Type` (`Increase` or `Decrease`).
2. **Real-Time Trigger (`updatedSalary`):** Automatically fires whenever a record in the `salaries` table is updated (`OLD.salary <> NEW.salary`) and inserts a log entry into the `Audit` table.
3. **Analytical Reporting:** Queries the audit log using window functions to calculate:
   * Total salary change count per employee
   * First recorded salary vs. latest salary per employee
   * Net cumulative salary change
   * Largest single salary increase per department

## 📂 Repository Structure
* `hr_salary_audit_system.sql` — Complete SQL script containing the audit table DDL, trigger definition, and window-function reporting queries.
