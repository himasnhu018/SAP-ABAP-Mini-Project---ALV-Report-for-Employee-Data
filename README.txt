SAP ABAP Mini Project — ALV Report for Employee Data
=====================================================
Author  : ABAP Developer
Date    : 2026-03-25
Version : 1.0

PROJECT FILE STRUCTURE
----------------------
1. ZEMPLOYEE_DATA_DDIC.abap    – DDIC definitions (Domains, Data Elements, Table)
2. ZEMPLOYEE_SAMPLE_DATA.abap  – Data load program (15 sample records)
3. ZEMPLOYEE_ALV_REPORT.abap   – Main ALV report using CL_SALV_TABLE
4. README.txt                  – This file


QUICK SETUP GUIDE
-----------------
Step 1 – DDIC (SE11)
  1. Create Domains     : ZEMP_ID_DOM, ZEMP_NAME_DOM, ZDEPT_DOM,
                          ZDESIG_DOM, ZSALARY_DOM, ZJOIN_DATE_DOM
  2. Create Data Elems  : ZEMP_ID, ZEMP_NAME, ZDEPARTMENT,
                          ZDESIGNATION, ZSALARY, ZJOIN_DATE
  3. Create Table       : ZEMPLOYEE_DATA (see ZEMPLOYEE_DATA_DDIC.abap)
  4. Activate all objects

Step 2 – Table Maintenance (SE54)
  1. Enter ZEMPLOYEE_DATA → Generate
  2. Function Group: ZEMP_MAINT_FG
  3. Maintenance Type: One Step → Generate → Activate

Step 3 – Load Sample Data (SE38)
  1. Create + Paste ZEMPLOYEE_DATA_LOAD from ZEMPLOYEE_SAMPLE_DATA.abap
  2. Activate → Execute (F8)
  3. Verify 15 records in SE16/SM30

Step 4 – Run ALV Report (SE38)
  1. Create + Paste ZEMPLOYEE_ALV_REPORT from ZEMPLOYEE_ALV_REPORT.abap
  2. Add Text Element: TEXT-001 = 'Employee Selection Criteria'
  3. Activate → Execute (F8)

Step 5 – Optional Transaction Code (SE93)
  Transaction: ZEA_REPORT → Program: ZEMPLOYEE_ALV_REPORT


TABLE STRUCTURE: ZEMPLOYEE_DATA
--------------------------------
Field         Key  Type   Len  Dec  Description
-----------   ---  ----   ---  ---  -----------
MANDT          PK  CLNT     3   -   Client
EMP_ID         PK  NUMC     8   -   Employee ID
EMP_NAME           CHAR    50   -   Full Name
DEPARTMENT         CHAR    30   -   Department
DESIGNATION        CHAR    40   -   Job Designation
SALARY             CURR    13   2   Monthly Salary
SALARY_CURR        CUKY     5   -   Currency Key
JOIN_DATE          DATS     8   -   Date of Joining


ALV FEATURES IMPLEMENTED
-------------------------
- Zebra (striped) row layout
- Column optimisation
- Custom column headers with short/medium/long text
- Currency formatting for SALARY (linked to SALARY_CURR)
- Default sort: Department ASC, Salary DESC
- Subtotals per Department
- Hotspot on EMP_ID (click to see employee detail popup)
- All standard toolbar functions (sort, filter, export, print)
- Record count in ALV header
- Hidden SALARY_CURR column (used as reference only)


SELECTION SCREEN
----------------
SO_DEPT  - Department filter (e.g., IT, HR, FIN)
SO_SAL   - Salary range (e.g., 60000 to 90000)
SO_DATE  - Join date range (e.g., 20190101 to 20221231)

Validation: Salary-From > Salary-To raises error
            JoinDate-From > JoinDate-To raises error


HANA OPTIMISATION
-----------------
- No SELECT * — fields explicitly named
- WHERE clause pushes filters to HANA layer
- Inline INTO TABLE @gt_employees (ABAP 7.4+ syntax)
- In-memory SORT instead of ORDER BY
- No nested queries


NAMING CONVENTIONS
------------------
Table      : ZEMPLOYEE_DATA
Program    : ZEMPLOYEE_ALV_REPORT
Data Load  : ZEMPLOYEE_DATA_LOAD
Domains    : Z<name>_DOM
Data Elems : Z<name>
Transaction: ZEA_REPORT


END OF README
