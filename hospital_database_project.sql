-- =========================================================================================================================================================================
-- PROJECT NAME      : Hospital Management Database & Analytical SQL Queries
-- AUTHOR            : Mohit Mahule
-- DATABASE ENGINE   : Oracle SQL Compatible
-- DESCRIPTION       : This script creates a production-grade relational schema, enforces integrity constraints, maps business workflows, 
--                     and contains detailed analytical queries (Joins, Subqueries, Normalization & ACID verification).
-- =========================================================================================================================================================================

-- =========================================================================================================================================================================
-- SECTION 1: DATABASE ARCHITECTURE & SCHEMA CREATION
-- =========================================================================================================================================================================

-- Drop existing tables to allow seamless re-execution
DROP TABLE DOCTORS;
DROP TABLE DPT;

----------------------------------------------------------------------------------------------
-- Table 1: Master Department Table (Parent Table)
----------------------------------------------------------------------------------------------
CREATE TABLE DPT
(
 DNO VARCHAR(4) PRIMARY KEY ,
 DPTNAME VARCHAR(10) NOT NULL,
 LOC VARCHAR(15)
);

----------------------------------------------------------------------------------------------
-- Table 2: Hospital Staff Table (Child Table)
----------------------------------------------------------------------------------------------
CREATE TABLE DOCTORS
(
 DID VARCHAR(4) PRIMARY KEY,
 DNAME VARCHAR(10) NOT NULL,
 JOB VARCHAR(15) NOT NULL,
 MGRID VARCHAR(4),
 HIREDATE DATE NOT NULL,
 SAL NUMBER(6) CHECK(SAL>0), 
 COMM NUMBER(5),
 DNO VARCHAR(4), 
CONSTRAINT FK_DEPT FOREIGN KEY(DNO) REFERENCES DPT(DNO)
);

-- =========================================================================================================================================================================
-- SECTION 2: DATA POPULATION & INSERTS
-- =========================================================================================================================================================================

-- Inserting Records into DPT
INSERT INTO DPT VALUES('D10','HEART','BERLIN');
INSERT INTO DPT VALUES('D20','PLASTIC','LOS ANGELES');
INSERT INTO DPT VALUES('D30','BRAIN','LONDON');
INSERT INTO DPT VALUES('D40','CANCER','BOSTON');

-- Inserting Records into DOCTORS
INSERT INTO DOCTORS VALUES('D101','ROBERTS','CARDIOLOGIST',NULL,'22-JAN-20',95000,NULL,'D10');
INSERT INTO DOCTORS VALUES('D102','LILY','SURGEON','D107','27-MAR-22',80000,5000,'D30');
INSERT INTO DOCTORS VALUES('D103','SKYE','ASSISTANT','D101','10-MAY-25',45000,NULL,'D10');
INSERT INTO DOCTORS VALUES('D104','JASPER','DERMATOLOGIST',NULL,'01-AUG-19',98000,NULL,'D20');
INSERT INTO DOCTORS VALUES('D105','VIOLET','SURGEON','D110','25-DEC-23',75000,4000,'D40');
INSERT INTO DOCTORS VALUES('D106','DAVIS','ASSISTANT','D104','18-FEB-24',70000,3000,'D20');
INSERT INTO DOCTORS VALUES('D107','HAZEL','NEUROLOGIST',NULL,'05-JUN-21',92000,NULL,'D30');
INSERT INTO DOCTORS VALUES('D108','AUSTIN','SURGEON','D101','23-SEP-23',98000,NULL,'D10');
INSERT INTO DOCTORS VALUES('D109','LEO','ASSISTANT','D102','26-JAN-20',48000,2000,'D30');
INSERT INTO DOCTORS VALUES('D110','BAKER','ONCOLOGIST',NULL,'14-APR-18',99000,NULL,'D40');
INSERT INTO DOCTORS VALUES('D111','SURGEON','ONCOLOGIST','D104','10-NOV-22',76000,0,'D20');
INSERT INTO DOCTORS VALUES('D112','MORGAN','RESIDENT','D104','05-MAY-25',42000,NULL,'D40');

COMMIT;

----------------------------------------------------------------------------------------------
-- COLUMN FORMATTING (FOR SQL*PLUS CONSOLE DISPLAY)
----------------------------------------------------------------------------------------------
COLUMN DID FORMAT A6;
COLUMN DNAME FORMAT A12;
COLUMN JOB FORMAT A15;
COLUMN MGRID FORMAT A8;
COLUMN HIREDATE FORMAT A15;
COLUMN SAL FORMAT 999999;
COLUMN COMM FORMAT 99999;
COLUMN DNO FORMAT A6;
COLUMN DPTNAME FORMAT A12;
COLUMN LOC FORMAT A15;

----------------------------------------------------------------------------------------------
-- SECTION 3: CORE INTERVIEW QUERY PRACTICE SET (Q1 - Q15)
----------------------------------------------------------------------------------------------

-- LEVEL 1: DATA FILTERING, NULL HANDLING & SORTING

-- Question 1: Fetch the details of all doctors whose designation is 'SURGEON' and salary > 75000.
SELECT * 
FROM DOCTORS 
WHERE JOB = 'SURGEON' AND SAL > 75000;

-- Question 2: Display the name, designation, and hiredate of doctors who do not report to any manager (MGRID IS NULL).
SELECT DNAME, JOB, HIREDATE 
FROM DOCTORS 
WHERE MGRID IS NULL;

-- Question 3: Retrieve the complete list of doctors sorted in descending order of their salary.
SELECT * 
FROM DOCTORS 
ORDER BY SAL DESC;

-- LEVEL 2: DATA AGGREGATION & ANALYTICAL GROUPING

-- Question 4: Calculate the total headcount of doctors and cumulative expenditure on salaries.
SELECT COUNT(DNAME) AS Total_Doctors, SUM(SAL) AS Total_Salary_Expenditure 
FROM DOCTORS;

-- Question 5: Determine the department-wise maximum and minimum salary scales allocated across different Department Numbers (DNO).
SELECT DNO, MAX(SAL) AS Max_Salary, MIN(SAL) AS Min_Salary 
FROM DOCTORS 
GROUP BY DNO;

-- Question 6: Identify and list only those Department Numbers (DNO) that house more than 2 doctors.
SELECT DNO, COUNT(DNAME) AS Doctor_Count 
FROM DOCTORS 
GROUP BY DNO 
HAVING COUNT(DNAME) > 2;

-- LEVEL 3: RELATIONAL DATA RETRIEVAL (JOINS)

-- Question 7: Fetch a report displaying the Doctor's Name, Department Name, and Location using Joins.
SELECT DOCTORS.DNAME, DPT.DPTNAME, DPT.LOC 
FROM DOCTORS, DPT 
WHERE DOCTORS.DNO = DPT.DNO;

-- Question 8: Extract names and salary details of doctors stationed in either 'NEW YORK' or 'CHICAGO'.
SELECT DOCTORS.DNAME, DOCTORS.SAL 
FROM DOCTORS, DPT 
WHERE DOCTORS.DNO = DPT.DNO AND DPT.LOC IN ('NEW YORK', 'CHICAGO');

-- Question 9: Formulate a query to display all department names, including those with zero doctors (Outer Join).
SELECT DPT.DPTNAME 
FROM DOCTORS, DPT 
WHERE DOCTORS.DNO(+) = DPT.DNO;

-- LEVEL 4: ADVANCED DATA ANALYTICS (SUBQUERIES)

-- Question 10: Write a subquery to fetch doctors whose salary exceeds the overall average salary of the entire hospital.
SELECT * 
FROM DOCTORS 
WHERE SAL > (SELECT AVG(SAL) FROM DOCTORS);

-- Question 11: Without using direct MAX function in main SELECT, write a query to extract the highest-paid doctor.
SELECT * 
FROM DOCTORS 
WHERE SAL = (SELECT MAX(SAL) FROM DOCTORS);

-- Question 12: Fetch names and profiles of doctors aligned with 'BRAIN' department using a nested subquery.
SELECT DNAME, JOB 
FROM DOCTORS 
WHERE DNO = (SELECT DNO FROM DPT WHERE DPTNAME = 'BRAIN');

-- LEVEL 5: COMPLEX HIERARCHICAL & LOGICAL SCENARIOS

-- Question 13: Generate a reporting hierarchy matrix that displays each Doctor's Name alongside their Manager's Name (Self-Join).
SELECT E1.DNAME AS Doctor_Name, E2.DNAME AS Manager_Name FROM DOCTORS E1, DOCTORS E2 WHERE E1.MGRID = E2.DID;

-- Question 14: Write a query to filter and extract profiles of medical specialists hired between '01-JAN-2020' and '31-DEC-2023'.
SELECT * FROM DOCTORS WHERE HIREDATE BETWEEN '01-JAN-20' AND '31-DEC-23';

-- Question 15: Compile a payroll report showcasing Name, Salary, Commission, and Total_Income (Handling Null values via NVL).
SELECT DNAME, SAL, COMM, (SAL + NVL(COMM, 0)) AS Total_Income FROM DOCTORS;


-- ====================================================================================
-- SECTION A: DATABASE NORMALIZATION SOLUTIONS
-- ====================================================================================

-- DATABASE NORMALIZATION TEST BLOCKS

-- Q16 (Fixing 1NF using Composite Primary Key)
CREATE TABLE DOC_PHONES (
    DID VARCHAR2(4),
    PHONE VARCHAR2(15),
    PRIMARY KEY (DID, PHONE)
);
INSERT INTO DOC_PHONES VALUES ('D101', '9876543210');
INSERT INTO DOC_PHONES VALUES ('D101', '9123456789');
COMMIT;

-- Q17 (Fixing 2NF/3NF Compliance)
CREATE TABLE HOSPITAL_LOC (
    DNO VARCHAR2(4) PRIMARY KEY,
    DPTNAME VARCHAR2(10),
    LOC VARCHAR2(15)
);
CREATE TABLE HOSPITAL_DUMP (
    DID VARCHAR2(4) PRIMARY KEY,
    DNAME VARCHAR2(10),
    DNO VARCHAR2(4),
    CONSTRAINT fk_demo FOREIGN KEY(DNO) REFERENCES HOSPITAL_LOC(DNO)    
);
COMMIT;

-- ====================================================================================
-- SECTION B: ACID PROPERTIES SOLUTIONS
-- ====================================================================================

-- Question 18 (Demonstrating Atomicity - All or Nothing): Reversing incomplete states via Rollback upon connection/system breaks.
-- Simulating Step 1 (Debit)
-- UPDATE ACCOUNTS SET BALANCE = BALANCE - 5000 WHERE USER_ID = 'PATIENT_01';
-- Sudden breakdown scenario occurs. Enforcing structural Atomicity rule:
ROLLBACK; 

-- Question 19 (Ensuring Consistency - Integrity Constraints Verification): Verifying engine behaviors on invalid data injections.
DROP TABLE SIMULATE_SALARY_CHECK CASCADE CONSTRAINTS;
CREATE TABLE SIMULATE_SALARY_CHECK (
   DID VARCHAR2(4) PRIMARY KEY,
   DNAME VARCHAR2(10) NOT NULL,
   SAL NUMBER(10) CHECK (SAL > 0)     
);
-- Valid Entry passes Consistency check:
INSERT INTO SIMULATE_SALARY_CHECK VALUES ('D101', 'FORD', 35000);
-- Invalid Data (Breaching Rule): Engine drops execution returning standard system flags (e.g., ORA-02290 Check Constraint Violated)
-- INSERT INTO SIMULATE_SALARY_CHECK VALUES ('D102', 'ERROR_ROW', -5000);
COMMIT;

-- Question 20 (Ensuring Durability - Permanent Database Storage): Securing volatile block operations straight onto persistent log segments.
-- INSERT INTO DOCTORS VALUES ('D113', 'SHARMA', 'RESIDENT', 'D104', '11-JUN-26', 45000, NULL, 'D40');
-- Hardening records permanently onto physical memory to withstand crash dependencies:
COMMIT;
-- =========================================================================================================================================================================
-- END OF DATABASE PROJECT SCRIPT
-- =========================================================================================================================================================================