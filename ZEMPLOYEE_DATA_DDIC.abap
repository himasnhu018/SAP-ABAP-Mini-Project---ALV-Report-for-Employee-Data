*&---------------------------------------------------------------------*
*& SAP ABAP Mini Project – ALV Report for Employee Data
*& File        : ZEMPLOYEE_DATA_DDIC.abap
*& Description : Data Dictionary (DDIC) Definitions
*&               Domains, Data Elements, and Transparent Table
*&               for Employee Data
*& Author      : ABAP Developer
*& Date        : 2026-03-25
*&---------------------------------------------------------------------*

*======================================================================
* SECTION 1: DOMAIN DEFINITIONS
* Domains define the technical characteristics (data type, length)
* and are reused across multiple data elements.
*======================================================================

*----------------------------------------------------------------------
* Domain: ZEMP_ID_DOM
* Purpose : Employee ID – 8-character numeric string
* Data Type: NUMC (Numeric text, no arithmetic)
* Length   : 8
* Use this domain in transaction SE11 → Domain tab
*----------------------------------------------------------------------
* Domain Name  : ZEMP_ID_DOM
* Short Desc   : Employee ID Domain
* Data Type    : NUMC
* Length       : 8
* Output Length: 8
* Lowercase    : No
* Search Help  : (if required) ZSH_EMPLOYEE

*----------------------------------------------------------------------
* Domain: ZEMP_NAME_DOM
* Purpose : Employee Name – 50-character text field
* Data Type: CHAR
* Length   : 50
*----------------------------------------------------------------------
* Domain Name  : ZEMP_NAME_DOM
* Short Desc   : Employee Name Domain
* Data Type    : CHAR
* Length       : 50
* Output Length: 50
* Lowercase    : Yes  (names can have mixed case)

*----------------------------------------------------------------------
* Domain: ZDEPT_DOM
* Purpose : Department name
* Data Type: CHAR
* Length   : 30
* Fixed Values (Value Table):
*   'HR'        = Human Resources
*   'IT'        = Information Technology
*   'FIN'       = Finance
*   'OPS'       = Operations
*   'SALES'     = Sales & Marketing
*   'LEGAL'     = Legal
*   'ADMIN'     = Administration
*----------------------------------------------------------------------
* Domain Name  : ZDEPT_DOM
* Short Desc   : Department Domain
* Data Type    : CHAR
* Length       : 30

*----------------------------------------------------------------------
* Domain: ZDESIG_DOM
* Purpose : Job designation / title
* Data Type: CHAR
* Length   : 40
*----------------------------------------------------------------------
* Domain Name  : ZDESIG_DOM
* Short Desc   : Designation Domain
* Data Type    : CHAR
* Length       : 40

*----------------------------------------------------------------------
* Domain: ZSALARY_DOM
* Purpose : Monthly salary in currency (CURR type requires reference
*           currency field in the table)
* Data Type: CURR
* Length   : 13
* Decimal  : 2
*----------------------------------------------------------------------
* Domain Name  : ZSALARY_DOM
* Short Desc   : Salary Domain
* Data Type    : CURR
* Length       : 13
* Decimals     : 2

*----------------------------------------------------------------------
* Domain: ZJOIN_DATE_DOM
* Purpose : Date of joining the organisation
* Data Type: DATS (SAP date: YYYYMMDD, 8 characters)
* Length   : 8
*----------------------------------------------------------------------
* Domain Name  : ZJOIN_DATE_DOM
* Short Desc   : Joining Date Domain
* Data Type    : DATS
* Length       : 8

*======================================================================
* SECTION 2: DATA ELEMENT DEFINITIONS
* Data elements define semantic meaning and attach field labels.
* Each data element uses exactly one domain.
*======================================================================

*----------------------------------------------------------------------
* Data Element: ZEMP_ID
* Domain      : ZEMP_ID_DOM
* Short Desc  : Employee ID
* Field Labels:
*   Short (10): Emp ID
*   Medium (20): Employee ID
*   Long  (40): Employee Identification Number
*   Heading(55): Emp ID
*----------------------------------------------------------------------

*----------------------------------------------------------------------
* Data Element: ZEMP_NAME
* Domain      : ZEMP_NAME_DOM
* Short Desc  : Employee Full Name
* Field Labels:
*   Short (10): Name
*   Medium (20): Employee Name
*   Long  (40): Full Name of Employee
*   Heading(55): Employee Name
*----------------------------------------------------------------------

*----------------------------------------------------------------------
* Data Element: ZDEPARTMENT
* Domain      : ZDEPT_DOM
* Short Desc  : Department
* Field Labels:
*   Short (10): Dept
*   Medium (20): Department
*   Long  (40): Employee Department
*   Heading(55): Department
*----------------------------------------------------------------------

*----------------------------------------------------------------------
* Data Element: ZDESIGNATION
* Domain      : ZDESIG_DOM
* Short Desc  : Designation
* Field Labels:
*   Short (10): Desig.
*   Medium (20): Designation
*   Long  (40): Job Designation / Title
*   Heading(55): Designation
*----------------------------------------------------------------------

*----------------------------------------------------------------------
* Data Element: ZSALARY
* Domain      : ZSALARY_DOM
* Short Desc  : Monthly Salary
* Field Labels:
*   Short (10): Salary
*   Medium (20): Monthly Salary
*   Long  (40): Monthly Gross Salary (Currency)
*   Heading(55): Monthly Salary
* Currency Field Reference: SALARY_CURR (field in table)
*----------------------------------------------------------------------

*----------------------------------------------------------------------
* Data Element: ZJOIN_DATE
* Domain      : ZJOIN_DATE_DOM
* Short Desc  : Date of Joining
* Field Labels:
*   Short (10): Join Date
*   Medium (20): Date of Joining
*   Long  (40): Date on Which Employee Joined
*   Heading(55): Date of Joining
*----------------------------------------------------------------------

*======================================================================
* SECTION 3: TRANSPARENT TABLE – ZEMPLOYEE_DATA
*
* A transparent table has a 1:1 mapping with a physical database table.
* Created via SE11 → Database Table.
*
* Table Properties:
*   Delivery Class : A  (Application data – customer maintained)
*   Data Browser   : Display/Maintenance Allowed
*======================================================================

*----------------------------------------------------------------------
* Table Name   : ZEMPLOYEE_DATA
* Short Desc   : Custom Employee Master Data Table
* Package      : ZEMPLOYEE_PKG  (custom development package)
* Delivery Cls : A
*----------------------------------------------------------------------
*
* FIELD DEFINITIONS
* -----------------
* Field Name    Key  Data Element    Domain           Type  Len Dec Description
* ----------    ---  ------------    ------           ----  --- --- -----------
* MANDT          PK  MANDT           MANDT            CLNT   3   0  Client (mandatory for all SAP tables)
* EMP_ID         PK  ZEMP_ID         ZEMP_ID_DOM      NUMC   8   0  Employee ID (Primary Key)
* EMP_NAME           ZEMP_NAME       ZEMP_NAME_DOM    CHAR  50   0  Employee Full Name
* DEPARTMENT         ZDEPARTMENT     ZDEPT_DOM        CHAR  30   0  Department
* DESIGNATION        ZDESIGNATION    ZDESIG_DOM       CHAR  40   0  Job Designation
* SALARY             ZSALARY         ZSALARY_DOM      CURR  13   2  Monthly Salary
* SALARY_CURR        WAERS           WAERS            CUKY   5   0  Currency Key (ref. for SALARY)
* JOIN_DATE          ZJOIN_DATE      ZJOIN_DATE_DOM   DATS   8   0  Date of Joining
*
* Primary Key: MANDT + EMP_ID
*
* Technical Settings:
*   Data Class   : APPL0 (Master data, transparent, small)
*   Size Category: 0     (Expected rows < 100)
*   Buffering    : Not Allowed (default for transactional master data)
*
* Enhancement Category: Can Be Enhanced (Character-Type or Numeric)
*----------------------------------------------------------------------

*======================================================================
* SECTION 4: TABLE MAINTENANCE (SE54)
* After creating the table, generate a Table Maintenance Generator
* via SE54 so that data can be inserted via SM30.
*
* Steps in SE54:
*  1. Enter table name ZEMPLOYEE_DATA
*  2. Click "Generate"
*  3. Set Authorization Group: &NC& (or a custom auth group)
*  4. Set Function Group: ZEMP_MAINT_FG
*  5. Choose Maintenance Type: One Step
*  6. Generate and Activate
*======================================================================

*======================================================================
* SECTION 5: ABAP TYPE DEFINITION (for use in the report program)
* This types block mirrors the database table structure exactly.
* Copy into the report or a type pool as needed.
*======================================================================

TYPES:
  BEGIN OF ty_employee,
    emp_id      TYPE numc8,       "Employee ID – 8-digit numeric text
    emp_name    TYPE char50,      "Employee Full Name
    department  TYPE char30,      "Department
    designation TYPE char40,      "Designation
    salary      TYPE p DECIMALS 2,"Monthly Salary (currency)
    salary_curr TYPE waers,       "Currency Key
    join_date   TYPE dats,        "Date of Joining (YYYYMMDD)
  END OF ty_employee.

"Internal table type
TYPES: tt_employee TYPE STANDARD TABLE OF ty_employee
                   WITH DEFAULT KEY.

*======================================================================
* END OF DDIC DEFINITION FILE
*======================================================================
