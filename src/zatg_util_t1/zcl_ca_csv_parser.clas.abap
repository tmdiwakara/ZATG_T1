CLASS zcl_ca_csv_parser DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    TYPES: BEGIN OF ty_field_mapping,
             field_name      TYPE string,
             position        TYPE i,
             conversion_exit TYPE string,  " e.g., 'ALPHA' for leading zeros, 'DATE' for date conversion
             date_format     TYPE string,  " e.g., 'DD.MM.YYYY', 'YYYY-MM-DD', 'MM/DD/YYYY'
           END OF ty_field_mapping,
           tt_field_mapping TYPE STANDARD TABLE OF ty_field_mapping WITH EMPTY KEY.

    CLASS-METHODS parse_csv
      IMPORTING
        iv_csv_content   TYPE string
        iv_has_header    TYPE abap_bool DEFAULT abap_true
        iv_delimiter     TYPE c DEFAULT ','
        it_field_mapping TYPE tt_field_mapping OPTIONAL
      EXPORTING
        et_data          TYPE ANY TABLE
        ev_error_message TYPE string.

    CLASS-METHODS convert_rawstring_to_csv
      IMPORTING
        iv_rawstring  TYPE xstring
      RETURNING
        VALUE(rv_csv) TYPE string
      RAISING
        cx_root.

  PRIVATE SECTION.
    CLASS-METHODS split_csv_line
      IMPORTING
        iv_line          TYPE string
        iv_delimiter     TYPE c
      RETURNING
        VALUE(rt_fields) TYPE string_table.

    CLASS-METHODS convert_date
      IMPORTING
        iv_date_string TYPE string
        iv_format      TYPE string
      RETURNING
        VALUE(rv_date) TYPE datum
      RAISING
        cx_root.

ENDCLASS.

CLASS zcl_ca_csv_parser IMPLEMENTATION.

  METHOD convert_rawstring_to_csv.
    DATA lv_xstring TYPE xstring.

    TRY.
        lv_xstring = iv_rawstring.
        rv_csv = xco_cp=>xstring( lv_xstring )->as_string( xco_cp_character=>code_page->utf_8 )->value.
      CATCH cx_root.
        rv_csv = iv_rawstring.
    ENDTRY.
  ENDMETHOD.

  METHOD split_csv_line.
    DATA: lv_field     TYPE string,
          lv_in_quotes TYPE abap_bool VALUE abap_false,
          lv_char      TYPE c LENGTH 1,
          lv_len       TYPE i,
          lv_pos       TYPE i VALUE 0.

    CLEAR rt_fields.

    " Handle empty line
    IF iv_line IS INITIAL.
      RETURN.
    ENDIF.

    lv_len = strlen( iv_line ).

    WHILE lv_pos < lv_len.
      lv_char = iv_line+lv_pos(1).

      IF lv_char = '"'.
        " Toggle quote state
        IF lv_in_quotes = abap_false.
          lv_in_quotes = abap_true.
        ELSE.
          " Check for escaped quote (two consecutive quotes)
          DATA(lv_next_pos) = lv_pos + 1.
          IF lv_next_pos < lv_len.
            DATA(lv_next_char) = iv_line+lv_next_pos(1).
            IF lv_next_char = '"'.
              lv_field = lv_field && '"'.
              lv_pos = lv_pos + 1. " Skip the second quote
            ELSE.
              lv_in_quotes = abap_false.
            ENDIF.
          ELSE.
            lv_in_quotes = abap_false.
          ENDIF.
        ENDIF.

      ELSEIF lv_char = iv_delimiter AND lv_in_quotes = abap_false.
        " End of field - append even if empty
        APPEND lv_field TO rt_fields.
        CLEAR lv_field.

      ELSE.
        " Regular character - add to field
        lv_field = lv_field && lv_char.
      ENDIF.

      lv_pos = lv_pos + 1.
    ENDWHILE.

    " Add the last field (even if empty)
    APPEND lv_field TO rt_fields.
  ENDMETHOD.


  METHOD convert_date.
    DATA: lv_day   TYPE string,
          lv_month TYPE string,
          lv_year  TYPE string,
          lv_clean TYPE string.

    CLEAR rv_date.

    IF iv_date_string IS INITIAL.
      RETURN.
    ENDIF.

    lv_clean = iv_date_string.
    CONDENSE lv_clean NO-GAPS.

    TRY.
        " Auto-detect format or use specified format
        IF iv_format IS NOT INITIAL.
          " Use specified format
          CASE iv_format.
            WHEN 'DD.MM.YYYY'.
              SPLIT lv_clean AT '.' INTO lv_day lv_month lv_year.
              rv_date = |{ lv_year }{ lv_month WIDTH = 2 ALIGN = RIGHT PAD = '0' }{ lv_day WIDTH = 2 ALIGN = RIGHT PAD = '0' }|.

            WHEN 'YYYY-MM-DD'.
              SPLIT lv_clean AT '-' INTO lv_year lv_month lv_day.
              rv_date = |{ lv_year }{ lv_month WIDTH = 2 ALIGN = RIGHT PAD = '0' }{ lv_day WIDTH = 2 ALIGN = RIGHT PAD = '0' }|.

            WHEN 'MM/DD/YYYY'.
              SPLIT lv_clean AT '/' INTO lv_month lv_day lv_year.
              rv_date = |{ lv_year }{ lv_month WIDTH = 2 ALIGN = RIGHT PAD = '0' }{ lv_day WIDTH = 2 ALIGN = RIGHT PAD = '0' }|.

            WHEN 'YYYYMMDD'.
              rv_date = lv_clean.
          ENDCASE.

        ELSE.
          " Auto-detect format based on delimiters and patterns
          IF lv_clean CA '.'.
            " Contains dots - likely DD.MM.YYYY or DD.MM.YY or MM.YYYY
            SPLIT lv_clean AT '.' INTO lv_day lv_month lv_year.

            IF lv_year IS INITIAL.
              " Only 2 parts - MM.YYYY format (default to first day)
              lv_year = lv_month.
              lv_month = lv_day.
              lv_day = '01'.
            ENDIF.

            IF strlen( lv_year ) = 2.
              lv_year = |20{ lv_year }|.  " Assume 20xx for 2-digit years
            ENDIF.
            rv_date = |{ lv_year }{ lv_month WIDTH = 2 ALIGN = RIGHT PAD = '0' }{ lv_day WIDTH = 2 ALIGN = RIGHT PAD = '0' }|.

          ELSEIF lv_clean CA '-'.
            " Contains dashes - likely YYYY-MM-DD or DD-MM-YYYY or YYYY-MM
            SPLIT lv_clean AT '-' INTO DATA(lv_part1) DATA(lv_part2) DATA(lv_part3).

            IF lv_part3 IS INITIAL.
              " Only 2 parts - YYYY-MM format (default to first day of month)
              IF strlen( lv_part1 ) = 4.
                rv_date = |{ lv_part1 }{ lv_part2 WIDTH = 2 ALIGN = RIGHT PAD = '0' }01|.
              ELSE.
                " MM-YYYY format
                IF strlen( lv_part2 ) = 2.
                  lv_part2 = |20{ lv_part2 }|.
                ENDIF.
                rv_date = |{ lv_part2 }{ lv_part1 WIDTH = 2 ALIGN = RIGHT PAD = '0' }01|.
              ENDIF.

            ELSEIF strlen( lv_part1 ) = 4.
              " YYYY-MM-DD format
              rv_date = |{ lv_part1 }{ lv_part2 WIDTH = 2 ALIGN = RIGHT PAD = '0' }{ lv_part3 WIDTH = 2 ALIGN = RIGHT PAD = '0' }|.
            ELSE.
              " DD-MM-YYYY format
              IF strlen( lv_part3 ) = 2.
                lv_part3 = |20{ lv_part3 }|.
              ENDIF.
              rv_date = |{ lv_part3 }{ lv_part2 WIDTH = 2 ALIGN = RIGHT PAD = '0' }{ lv_part1 WIDTH = 2 ALIGN = RIGHT PAD = '0' }|.
            ENDIF.

          ELSEIF lv_clean CA '/'.
            " Contains slashes - likely MM/DD/YYYY or DD/MM/YYYY or MM/YYYY
            SPLIT lv_clean AT '/' INTO lv_month lv_day lv_year.

            IF lv_year IS INITIAL.
              " Only 2 parts - MM/YYYY format (default to first day)
              lv_year = lv_day.
              lv_day = '01'.
            ENDIF.

            IF strlen( lv_year ) = 2.
              lv_year = |20{ lv_year }|.
            ENDIF.
            rv_date = |{ lv_year }{ lv_month WIDTH = 2 ALIGN = RIGHT PAD = '0' }{ lv_day WIDTH = 2 ALIGN = RIGHT PAD = '0' }|.

          ELSEIF strlen( lv_clean ) = 8 AND lv_clean CO '0123456789'.
            " Already in YYYYMMDD format
            rv_date = lv_clean.

          ELSEIF strlen( lv_clean ) = 6 AND lv_clean CO '0123456789'.
            " 6 digits - could be YYYYMM or DDMMYY or MMYYYY
            DATA(lv_first4) = lv_clean+0(4).
            DATA(lv_last2) = lv_clean+4(2).

            " Check if first 4 digits look like a year (19xx or 20xx)
            IF lv_first4 >= '1900' AND lv_first4 <= '2100'.
              " YYYYMM format - assume first day of month
              rv_date = |{ lv_first4 }{ lv_last2 }01|.
            ELSE.
              " DDMMYY format
              lv_day   = lv_clean+0(2).
              lv_month = lv_clean+2(2).
              lv_year  = |20{ lv_clean+4(2) }|.
              rv_date = |{ lv_year }{ lv_month }{ lv_day }|.
            ENDIF.

          ELSE.
            " Cannot determine format
            RAISE EXCEPTION TYPE cx_sy_conversion_no_date_time.
          ENDIF.
        ENDIF.

        " Basic validation: check if result is 8 digits
        IF strlen( rv_date ) <> 8 OR rv_date NA '0123456789'.
          CLEAR rv_date.
        ENDIF.

      CATCH cx_root.
        CLEAR rv_date.
    ENDTRY.
  ENDMETHOD.

  METHOD parse_csv.
    DATA: lt_csv_lines TYPE string_table,
          lv_start_row TYPE i VALUE 1.

    CLEAR: et_data, ev_error_message.

    " Split CSV into lines
    SPLIT iv_csv_content AT cl_abap_char_utilities=>cr_lf INTO TABLE lt_csv_lines.

    " Skip header if specified
    IF iv_has_header = abap_true.
      lv_start_row = 2.
    ENDIF.

    " Parse each line
    LOOP AT lt_csv_lines INTO DATA(lv_line) FROM lv_start_row.
      CHECK lv_line IS NOT INITIAL.

      DATA(lt_fields) = split_csv_line(
        iv_line = lv_line
        iv_delimiter = iv_delimiter ).

      " Map to target structure
      DATA lr_line TYPE REF TO data.
      CREATE DATA lr_line LIKE LINE OF et_data.
      ASSIGN lr_line->* TO FIELD-SYMBOL(<ls_line>).

      IF it_field_mapping IS NOT INITIAL.
        " Use explicit mapping
        LOOP AT it_field_mapping INTO DATA(ls_mapping).
          ASSIGN COMPONENT ls_mapping-field_name OF STRUCTURE <ls_line> TO FIELD-SYMBOL(<lv_field>).
          IF sy-subrc = 0 AND ls_mapping-position <= lines( lt_fields ).
            DATA(lv_value) = lt_fields[ ls_mapping-position ].

            " Apply conversion exit if specified
            " Note: Conversion happens during assignment to typed field
            IF ls_mapping-conversion_exit = 'ALPHA'.
              " For ALPHA conversion (LIFNR, MATNR, KUNNR, etc.)
              " The target field must have ALPHA conversion exit in its data element
              <lv_field> = |{ lv_value ALPHA = IN }|.

            ELSEIF ls_mapping-conversion_exit = 'DATE'.
              " Date conversion (auto-detects format if date_format not specified)
              TRY.
                  <lv_field> = convert_date(
                    iv_date_string = lv_value
                    iv_format      = ls_mapping-date_format ).
                CATCH cx_root.
                  " If date conversion fails, leave field initial
                  CLEAR <lv_field>.
              ENDTRY.

            ELSE.
              " Direct assignment for other fields
              <lv_field> = lv_value.
            ENDIF.
          ENDIF.
        ENDLOOP.
      ELSE.
        " Auto-map by position
        DO.
          DATA(lv_index) = sy-index.
          ASSIGN COMPONENT lv_index OF STRUCTURE <ls_line> TO <lv_field>.
          IF sy-subrc <> 0 OR lv_index > lines( lt_fields ).
            EXIT.
          ENDIF.
          <lv_field> = CONV #( lt_fields[ lv_index ] ).
        ENDDO.
      ENDIF.

      INSERT <ls_line> INTO TABLE et_data.
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.

