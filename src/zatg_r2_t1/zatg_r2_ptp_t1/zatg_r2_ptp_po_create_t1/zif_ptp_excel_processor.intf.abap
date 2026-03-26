INTERFACE zif_ptp_excel_processor PUBLIC.

  "----------------------------------------------------------------------
  " Type definitions for Excel data processing
  "----------------------------------------------------------------------

  " Column header mapping
  TYPES: BEGIN OF ty_column_header,
           column TYPE i,
           header TYPE string,
         END OF ty_column_header.
  TYPES: tt_column_headers TYPE STANDARD TABLE OF ty_column_header WITH DEFAULT KEY.

  " Excel cell data (from XLS_TO_ITAB)
  TYPES: BEGIN OF ty_excel_cell,
           row   TYPE i,
           col   TYPE i,
           value TYPE string,
         END OF ty_excel_cell.
  TYPES: tt_excel_cells TYPE STANDARD TABLE OF ty_excel_cell WITH DEFAULT KEY.

  " Validation result
  TYPES: BEGIN OF ty_validation_result,
           is_valid      TYPE abap_bool,
           error_field   TYPE string,
           error_message TYPE string,
         END OF ty_validation_result.

  " Processing result
  TYPES: BEGIN OF ty_processing_result,
           row_number TYPE i,
           status     TYPE c LENGTH 1,  " S=Success, E=Error, I=Info, W=Warning
           message    TYPE string,
           field_name TYPE string,
         END OF ty_processing_result.
  TYPES: tt_processing_results TYPE STANDARD TABLE OF ty_processing_result WITH DEFAULT KEY.

  "----------------------------------------------------------------------
  " Constants
  "----------------------------------------------------------------------
  CONSTANTS: BEGIN OF gc_status,
               success TYPE c LENGTH 1 VALUE 'S',
               error   TYPE c LENGTH 1 VALUE 'E',
               info    TYPE c LENGTH 1 VALUE 'I',
               warning TYPE c LENGTH 1 VALUE 'W',
             END OF gc_status.

  "----------------------------------------------------------------------
  " Methods
  "----------------------------------------------------------------------

  " Get column header definitions for the Excel template
  METHODS get_column_headers
    RETURNING VALUE(rt_headers) TYPE tt_column_headers.

  " Validate Excel headers match expected template
  METHODS validate_headers
    IMPORTING
      it_excel_cells   TYPE tt_excel_cells
      iv_header_row    TYPE i DEFAULT 1
    RETURNING
      VALUE(rs_result) TYPE ty_validation_result.

  " Parse Excel cells into internal table
  METHODS parse_excel_data
    IMPORTING
      it_excel_cells TYPE tt_excel_cells
      iv_start_row   TYPE i DEFAULT 2
    EXPORTING
      et_data        TYPE ANY TABLE
      et_results     TYPE tt_processing_results.

  " Validate mandatory fields for a single row
  METHODS validate_mandatory_fields
    IMPORTING
      is_row           TYPE any
    RETURNING
      VALUE(rs_result) TYPE ty_validation_result.

  " Process Excel upload (main entry point)
  METHODS process_upload
    IMPORTING
      iv_file_id TYPE zfileid
      iv_test_run     TYPE abap_bool DEFAULT abap_false
    EXPORTING
      er_data     TYPE REF TO data
      et_results      TYPE tt_processing_results.

  " Get template column count
  METHODS get_column_count
    RETURNING VALUE(rv_count) TYPE i.

  " Get template name/description
  METHODS get_template_name
    RETURNING VALUE(rv_name) TYPE string.

  METHODS convert_row_to_structure
    IMPORTING
      it_row_values TYPE string_table
      iv_row_number TYPE i
    EXPORTING
      es_data       TYPE any
      es_result     TYPE ty_processing_result.

ENDINTERFACE.
