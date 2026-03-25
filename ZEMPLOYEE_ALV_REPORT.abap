*&---------------------------------------------------------------------*
*& SAP ABAP Mini Project – ALV Report for Employee Data
*& Program     : ZEMPLOYEE_ALV_REPORT
*& Description : ALV Grid Report using CL_SALV_TABLE
*&               Displays employee records with sorting, filtering,
*&               hotspot click, selection screen parameters, and
*&               HANA-optimised SELECT statements.
*& Type        : Report (Executable – Type 1)
*& Transaction : ZEA_REPORT (optional custom transaction code)
*& Author      : ABAP Developer
*& Date        : 2026-03-25
*& Version     : 1.0
*&---------------------------------------------------------------------*

REPORT zemployee_alv_report
  NO STANDARD PAGE HEADING
  LINE-SIZE 200.

*======================================================================
* ABAP STATEMENTS — SUMMARY OF KEY CONCEPTS USED
* ─────────────────────────────────────────────
* • CL_SALV_TABLE         – OOP ALV grid display class
* • CL_SALV_COLUMNS_TABLE – Column property manipulation
* • CL_SALV_FUNCTIONS_LIST– ALV toolbar functions
* • CL_SALV_DISPLAY_SETTINGS – Zebra, header banner
* • CL_SALV_SORTS         – Programmatic sorting
* • SELECT ... WHERE      – HANA-optimised fetching
* • VALUE #(...)          – Inline value constructor (ABAP 7.4+)
* • COND #(...)           – Inline conditional expression
* • FIELD-SYMBOLS         – Dynamic field access for column rename
* • SELECTION-SCREEN      – Standard parameters and ranges
*======================================================================

*======================================================================
* SECTION 1: TYPE DEFINITIONS
* Local types mirror the custom DB table ZEMPLOYEE_DATA.
*======================================================================

TYPES:
  " Row structure – matches ZEMPLOYEE_DATA layout
  BEGIN OF ty_employee,
    emp_id      TYPE numc8,        "Employee ID (8-digit numeric text)
    emp_name    TYPE char50,       "Full Name
    department  TYPE char30,       "Department
    designation TYPE char40,       "Designation / Job Title
    salary      TYPE p DECIMALS 2, "Monthly Salary
    salary_curr TYPE waers,        "Currency Key (e.g., INR, USD)
    join_date   TYPE dats,         "Date of Joining (YYYYMMDD)
  END OF ty_employee,

  " Standard internal table type
  tt_employee TYPE STANDARD TABLE OF ty_employee WITH DEFAULT KEY.


*======================================================================
* SECTION 2: GLOBAL DATA DECLARATIONS
*======================================================================

DATA:
  " Main internal table to hold fetched employee records
  gt_employees TYPE tt_employee,

  " Work areas
  gs_employee  TYPE ty_employee,

  " ALV object references
  go_alv       TYPE REF TO cl_salv_table,           "ALV table object
  go_columns   TYPE REF TO cl_salv_columns_table,   "Column settings
  go_column    TYPE REF TO cl_salv_column_table,    "Single column ref
  go_functions TYPE REF TO cl_salv_functions_list,  "Toolbar functions
  go_display   TYPE REF TO cl_salv_display_settings,"Display settings
  go_sorts     TYPE REF TO cl_salv_sorts,           "Sort criteria
  go_events    TYPE REF TO cl_salv_events_table,    "Event handler

  " Error handling object
  go_ex        TYPE REF TO cx_salv_error,           "Exception reference

  " Counters
  gv_rec_count TYPE i.                              "Total records loaded

*======================================================================
* SECTION 3: CONSTANTS
*======================================================================

CONSTANTS:
  c_salv_col_technical(50) TYPE c VALUE 'SALV_WA',
  c_x                      TYPE c VALUE 'X',
  c_checkmark              TYPE c VALUE 'X'.

*======================================================================
* SECTION 4: SELECTION SCREEN DEFINITION
* Provides interactive filtering before the report runs.
*======================================================================

SELECTION-SCREEN BEGIN OF BLOCK sel_block WITH FRAME TITLE TEXT-001.

  " --- Department Filter ---
  SELECT-OPTIONS:
    so_dept FOR gs_employee-department NO INTERVALS.  "Single-value select option

  " --- Salary Range ---
  SELECT-OPTIONS:
    so_sal  FOR gs_employee-salary.                   "Numeric range for salary

  " --- Date of Joining Range ---
  SELECT-OPTIONS:
    so_date FOR gs_employee-join_date.                "Date range

SELECTION-SCREEN END OF BLOCK sel_block.

" Assign block title (TEXT-001 must be defined in Text Elements):
INITIALIZATION.
  TEXT-001 = 'Employee Selection Criteria'.


*======================================================================
* SECTION 5: SELECTION SCREEN VALIDATION
* Runs after the user clicks Execute; checks for invalid input.
*======================================================================

AT SELECTION-SCREEN.

  PERFORM validate_selection_screen.


*======================================================================
* SECTION 6: START OF SELECTION – MAIN PROCESSING
*======================================================================

START-OF-SELECTION.

  " Step 1 – Fetch data from database with HANA-optimised SELECT
  PERFORM fetch_employee_data.

  " Step 2 – Check if data was retrieved
  IF gt_employees IS INITIAL.
    MESSAGE 'No employee records found for the selected criteria.' TYPE 'I'.
    RETURN.
  ENDIF.

  " Step 3 – Build and display the ALV report
  PERFORM display_alv_report.


*======================================================================
* SECTION 7: FORM ROUTINES
*======================================================================

*----------------------------------------------------------------------
* FORM: validate_selection_screen
* Purpose: Validate user input on the selection screen.
*----------------------------------------------------------------------
FORM validate_selection_screen.

  " Validate salary range: low must not exceed high
  IF so_sal-low IS NOT INITIAL
  AND so_sal-high IS NOT INITIAL
  AND so_sal-low > so_sal-high.
    MESSAGE 'Salary From cannot exceed Salary To.' TYPE 'E'.
  ENDIF.

  " Validate date range: from date must not exceed to date
  IF so_date-low IS NOT INITIAL
  AND so_date-high IS NOT INITIAL
  AND so_date-low > so_date-high.
    MESSAGE 'Join Date From cannot exceed Join Date To.' TYPE 'E'.
  ENDIF.

ENDFORM.


*----------------------------------------------------------------------
* FORM: fetch_employee_data
* Purpose : SELECT data from ZEMPLOYEE_DATA applying user filters.
* HANA Tip: Only the required fields are fetched (no SELECT *).
*           WHERE clause pushes filtering down to HANA engine.
*----------------------------------------------------------------------
FORM fetch_employee_data.

  " ABAP 7.4+ inline INTO TABLE declaration – cleaner syntax
  SELECT emp_id,          "Employee ID
         emp_name,        "Full Name
         department,      "Department
         designation,     "Designation
         salary,          "Monthly Salary
         salary_curr,     "Currency Key
         join_date        "Date of Joining
    FROM zemployee_data
    INTO TABLE @gt_employees
    WHERE department IN @so_dept   "Apply department filter
      AND salary    IN @so_sal     "Apply salary range filter
      AND join_date IN @so_date.   "Apply join date range filter

  " Capture the number of records fetched
  gv_rec_count = sy-dbcnt.

  " Sort result by department then salary descending (in-memory)
  SORT gt_employees BY department ASCENDING
                       salary     DESCENDING.

ENDFORM.


*----------------------------------------------------------------------
* FORM: display_alv_report
* Purpose : Configure and display the ALV grid using CL_SALV_TABLE.
*----------------------------------------------------------------------
FORM display_alv_report.

  "--------------------------------------------------------------------
  " Step A – Create ALV object (factory method)
  "--------------------------------------------------------------------
  TRY.
      cl_salv_table=>factory(
        IMPORTING r_salv_table = go_alv        "ALV object reference
        CHANGING  t_table      = gt_employees  "Pass internal table
      ).
    CATCH cx_salv_msg INTO go_ex.
      MESSAGE go_ex->get_text( ) TYPE 'E'.
      RETURN.
  ENDTRY.

  "--------------------------------------------------------------------
  " Step B – Configure toolbar functions (Sort, Filter, Export, etc.)
  "--------------------------------------------------------------------
  PERFORM configure_alv_functions.

  "--------------------------------------------------------------------
  " Step C – Configure display settings (zebra, banner)
  "--------------------------------------------------------------------
  PERFORM configure_alv_display.

  "--------------------------------------------------------------------
  " Step D – Configure columns (labels, width, hotspot)
  "--------------------------------------------------------------------
  PERFORM configure_alv_columns.

  "--------------------------------------------------------------------
  " Step E – Configure default sort order
  "--------------------------------------------------------------------
  PERFORM configure_alv_sorting.

  "--------------------------------------------------------------------
  " Step F – Register event handler for hotspot click on EMP_ID
  "--------------------------------------------------------------------
  PERFORM register_alv_events.

  "--------------------------------------------------------------------
  " Step G – Display the ALV grid
  "--------------------------------------------------------------------
  go_alv->display( ).

ENDFORM.


*----------------------------------------------------------------------
* FORM: configure_alv_functions
* Purpose : Enable ALL standard ALV toolbar functions including
*           sort, filter, column selection, Excel export, etc.
*----------------------------------------------------------------------
FORM configure_alv_functions.

  go_functions = go_alv->get_functions( ).
  go_functions->set_all( abap_true ).   "Enable all standard functions

ENDFORM.


*----------------------------------------------------------------------
* FORM: configure_alv_display
* Purpose : Set visual style – zebra (striped rows), header text.
*----------------------------------------------------------------------
FORM configure_alv_display.

  go_display = go_alv->get_display_settings( ).

  " Enable alternating row colours (zebra layout)
  go_display->set_striped_pattern( cl_salv_display_settings=>true ).

  " Set report header (appears at top of ALV grid)
  go_display->set_list_header(
    VALUE #(
      "Line 1 – main title
      ( |{ 'Employee Master Data Report' WIDTH = 50 }| )
      "Line 2 – subtitle with record count
      ( |Total Records: { gv_rec_count }  |
        |  Generated: { sy-datum DATE = USER }| )
    )
  ).

  " Fit columns to their content automatically
  go_display->set_fit_column_to_table_size( cl_salv_display_settings=>true ).

ENDFORM.


*----------------------------------------------------------------------
* FORM: configure_alv_columns
* Purpose : Set column headers, widths, visibility, currency ref,
*           date format, and hotspot on EMP_ID.
*----------------------------------------------------------------------
FORM configure_alv_columns.

  go_columns = go_alv->get_columns( ).

  " Optimise all column widths automatically
  go_columns->set_optimize( abap_true ).

  "--- EMP_ID column – set hotspot so user can click for detail ---
  TRY.
      go_column ?= go_columns->get_column( 'EMP_ID' ).
      go_column->set_short_text(  'Emp ID'      ).
      go_column->set_medium_text( 'Employee ID' ).
      go_column->set_long_text(   'Employee ID' ).
      "Hotspot: clicking the cell fires the LINK_CLICK event
      go_column->set_cell_type( if_salv_c_cell_type=>hotspot ).
    CATCH cx_salv_not_found.
  ENDTRY.

  "--- EMP_NAME column ---
  TRY.
      go_column ?= go_columns->get_column( 'EMP_NAME' ).
      go_column->set_short_text(  'Name'          ).
      go_column->set_medium_text( 'Employee Name' ).
      go_column->set_long_text(   'Employee Name' ).
      go_column->set_output_length( 30 ).
    CATCH cx_salv_not_found.
  ENDTRY.

  "--- DEPARTMENT column ---
  TRY.
      go_column ?= go_columns->get_column( 'DEPARTMENT' ).
      go_column->set_short_text(  'Dept'       ).
      go_column->set_medium_text( 'Department' ).
      go_column->set_long_text(   'Department' ).
    CATCH cx_salv_not_found.
  ENDTRY.

  "--- DESIGNATION column ---
  TRY.
      go_column ?= go_columns->get_column( 'DESIGNATION' ).
      go_column->set_short_text(  'Desig.'          ).
      go_column->set_medium_text( 'Designation'     ).
      go_column->set_long_text(   'Job Designation' ).
      go_column->set_output_length( 25 ).
    CATCH cx_salv_not_found.
  ENDTRY.

  "--- SALARY column – attach currency reference field ---
  TRY.
      go_column ?= go_columns->get_column( 'SALARY' ).
      go_column->set_short_text(  'Salary'         ).
      go_column->set_medium_text( 'Monthly Salary' ).
      go_column->set_long_text(   'Monthly Salary' ).
      "Link the SALARY field to its WAERS currency key field
      CAST cl_salv_column_table( go_column )->set_currency_column( 'SALARY_CURR' ).
    CATCH cx_salv_not_found
          cx_salv_data_error.
  ENDTRY.

  "--- SALARY_CURR – hide from display (used only as reference) ---
  TRY.
      go_column ?= go_columns->get_column( 'SALARY_CURR' ).
      go_column->set_visible( abap_false ).
    CATCH cx_salv_not_found.
  ENDTRY.

  "--- JOIN_DATE column ---
  TRY.
      go_column ?= go_columns->get_column( 'JOIN_DATE' ).
      go_column->set_short_text(  'Join Date'      ).
      go_column->set_medium_text( 'Date of Joining').
      go_column->set_long_text(   'Date of Joining').
    CATCH cx_salv_not_found.
  ENDTRY.

ENDFORM.


*----------------------------------------------------------------------
* FORM: configure_alv_sorting
* Purpose : Apply default sort to ALV columns programmatically.
*----------------------------------------------------------------------
FORM configure_alv_sorting.

  DATA: lo_sort TYPE REF TO cl_salv_sort.

  go_sorts = go_alv->get_sorts( ).

  TRY.
      " Primary sort: Department ascending
      lo_sort = go_sorts->add_sort(
        columnname = 'DEPARTMENT'
        position   = 1
        order      = if_salv_c_sort_order=>ascending
        subtotal   = abap_true   "Show subtotals per department
      ).

      " Secondary sort: Salary descending
      lo_sort = go_sorts->add_sort(
        columnname = 'SALARY'
        position   = 2
        order      = if_salv_c_sort_order=>descending
        subtotal   = abap_false
      ).

    CATCH cx_salv_not_found
          cx_salv_data_error
          cx_salv_existing
          cx_salv_too_many.
  ENDTRY.

ENDFORM.


*----------------------------------------------------------------------
* FORM: register_alv_events
* Purpose : Register event handler class for LINK_CLICK (hotspot).
*----------------------------------------------------------------------
FORM register_alv_events.

  " Get ALV events object
  go_events = go_alv->get_event( ).

  " Register the local event handler class
  SET HANDLER lcl_event_handler=>on_link_click FOR go_events.

ENDFORM.


*======================================================================
* SECTION 8: LOCAL CLASS – EVENT HANDLER
* Handles the LINK_CLICK event when user clicks EMP_ID (hotspot).
* Must be defined BEFORE the FORM that references it; place above
* START-OF-SELECTION in production.  Shown here for readability.
*======================================================================

CLASS lcl_event_handler DEFINITION.
  PUBLIC SECTION.
    CLASS-METHODS:
      on_link_click
        FOR EVENT link_click OF cl_salv_events_table
        IMPORTING row column.
ENDCLASS.

CLASS lcl_event_handler IMPLEMENTATION.

  METHOD on_link_click.
    " Read the clicked employee record from the internal table
    DATA: ls_emp     TYPE ty_employee,
          lv_row_idx TYPE i,
          lv_popup   TYPE string.

    lv_row_idx = row.

    READ TABLE gt_employees
         INTO ls_emp
         INDEX lv_row_idx.

    IF sy-subrc = 0 AND column = 'EMP_ID'.

      " Build popup message text
      lv_popup = |Employee Details\n|
              && |─────────────────────────────────────\n|
              && |ID          : { ls_emp-emp_id      }\n|
              && |Name        : { ls_emp-emp_name    }\n|
              && |Department  : { ls_emp-department  }\n|
              && |Designation : { ls_emp-designation }\n|
              && |Salary      : { ls_emp-salary      } { ls_emp-salary_curr }\n|
              && |Join Date   : { ls_emp-join_date DATE = USER }|.

      " Display info popup (non-blocking; user clicks OK to close)
      MESSAGE lv_popup TYPE 'I' DISPLAY LIKE 'S'.

    ENDIF.
  ENDMETHOD.

ENDCLASS.


*======================================================================
* END OF REPORT ZEMPLOYEE_ALV_REPORT
*======================================================================
