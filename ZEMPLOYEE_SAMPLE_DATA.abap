*&---------------------------------------------------------------------*
*& SAP ABAP Mini Project – ALV Report for Employee Data
*& File        : ZEMPLOYEE_SAMPLE_DATA.abap
*& Description : Sample Data Insertion Program
*&               Run this program ONCE to populate ZEMPLOYEE_DATA
*&               with 15 sample employee records.
*& Transaction : SE38 → Run as executable program (type 1)
*& Author      : ABAP Developer
*& Date        : 2026-03-25
*&---------------------------------------------------------------------*

REPORT zemployee_data_load NO STANDARD PAGE HEADING.

*======================================================================
* TYPES & CONSTANTS
*======================================================================
TYPES:
  BEGIN OF ty_emp,
    emp_id      TYPE numc8,
    emp_name    TYPE char50,
    department  TYPE char30,
    designation TYPE char40,
    salary      TYPE p DECIMALS 2,
    salary_curr TYPE waers,
    join_date   TYPE dats,
  END OF ty_emp.

CONSTANTS: c_curr TYPE waers VALUE 'INR'.   "Indian Rupee – change if needed

*======================================================================
* INTERNAL TABLE WITH SAMPLE DATA
*======================================================================
DATA: lt_employees TYPE STANDARD TABLE OF ty_emp WITH DEFAULT KEY,
      ls_emp       TYPE ty_emp,
      lv_inserted  TYPE i VALUE 0,
      lv_failed    TYPE i VALUE 0.

*----------------------------------------------------------------------
* Fill internal table with 15 sample employee records
*----------------------------------------------------------------------
DEFINE add_employee.  "Macro for brevity
  ls_emp-emp_id      = &1.
  ls_emp-emp_name    = &2.
  ls_emp-department  = &3.
  ls_emp-designation = &4.
  ls_emp-salary      = &5.
  ls_emp-salary_curr = c_curr.
  ls_emp-join_date   = &6.
  APPEND ls_emp TO lt_employees.
END-OF-DEFINITION.

*         ID          Name                     Dept     Designation                  Salary      JoinDate
add_employee '00000001' 'Aarav Sharma'          'IT'    'Senior ABAP Developer'    85000.00   '20190615'.
add_employee '00000002' 'Priya Mehta'           'HR'    'HR Manager'               75000.00   '20170322'.
add_employee '00000003' 'Rohan Verma'           'FIN'   'Financial Analyst'        70000.00   '20201101'.
add_employee '00000004' 'Sneha Iyer'            'SALES' 'Sales Executive'          55000.00   '20210801'.
add_employee '00000005' 'Vikram Singh'          'OPS'   'Operations Head'          95000.00   '20150210'.
add_employee '00000006' 'Divya Nair'            'LEGAL' 'Legal Advisor'            80000.00   '20180903'.
add_employee '00000007' 'Karthik Reddy'         'IT'    'SAP Basis Consultant'     90000.00   '20161225'.
add_employee '00000008' 'Meena Pillai'          'ADMIN' 'Office Administrator'     45000.00   '20220115'.
add_employee '00000009' 'Ankit Joshi'           'IT'    'ABAP Developer'           72000.00   '20200706'.
add_employee '00000010' 'Neha Gupta'            'HR'    'Talent Acquisition Lead'  68000.00   '20190420'.
add_employee '00000011' 'Suresh Kumar'          'FIN'   'Senior Accountant'        65000.00   '20130830'.
add_employee '00000012' 'Pooja Patel'           'SALES' 'Regional Sales Manager'   88000.00   '20180615'.
add_employee '00000013' 'Rahul Bose'            'OPS'   'Supply Chain Analyst'     62000.00   '20211204'.
add_employee '00000014' 'Aishwarya Choudhary'   'LEGAL' 'Compliance Officer'       73000.00   '20170711'.
add_employee '00000015' 'Manish Trivedi'        'ADMIN' 'Executive Assistant'      48000.00   '20230301'.

*======================================================================
* INSERT RECORDS INTO DATABASE TABLE
*======================================================================
START-OF-SELECTION.

  "First, clear existing data to avoid duplicate key errors (optional)
  "Uncomment the DELETE below only if re-running the load program:
  * DELETE FROM zemployee_data WHERE emp_id IN (SELECT emp_id FROM zemployee_data).

  "Loop through internal table and insert each record individually
  LOOP AT lt_employees INTO ls_emp.

    "Map internal table structure to DB table structure
    INSERT INTO zemployee_data VALUES @( VALUE zemployee_data(
        mandt       = sy-mandt              "Current client
        emp_id      = ls_emp-emp_id
        emp_name    = ls_emp-emp_name
        department  = ls_emp-department
        designation = ls_emp-designation
        salary      = ls_emp-salary
        salary_curr = ls_emp-salary_curr
        join_date   = ls_emp-join_date
    ) ).

    IF sy-subrc = 0.
      lv_inserted = lv_inserted + 1.
    ELSE.
      lv_failed = lv_failed + 1.
      WRITE: / |Record { ls_emp-emp_id } ({ ls_emp-emp_name }) – Insert FAILED (already exists?)|.
    ENDIF.

  ENDLOOP.

*======================================================================
* SUMMARY OUTPUT
*======================================================================
  SKIP 1.
  WRITE: / '============================================'.
  WRITE: / ' ZEMPLOYEE_DATA – Data Load Summary'.
  WRITE: / '============================================'.
  WRITE: / |  Records Inserted Successfully : { lv_inserted }|.
  WRITE: / |  Records Failed / Skipped      : { lv_failed   }|.
  WRITE: / '============================================'.

  IF lv_failed = 0.
    WRITE: / ' All 15 records loaded successfully!'.
  ELSE.
    WRITE: / ' Check failed records above – possible duplicate keys.'.
    WRITE: / ' Delete existing records via SM30 and rerun if needed.'.
  ENDIF.

*======================================================================
* ALTERNATIVE: Direct INSERT using a single INSERT statement
* (Uncomment block below and comment out the LOOP above if preferred)
*======================================================================
* INSERT zemployee_data FROM TABLE @lt_employees.
* IF sy-subrc = 0.
*   WRITE: / |All { lines( lt_employees ) } records inserted.|.
* ELSE.
*   WRITE: / 'Some records may have failed – check for duplicates.'.
* ENDIF.

*======================================================================
* END OF SAMPLE DATA PROGRAM
*======================================================================
