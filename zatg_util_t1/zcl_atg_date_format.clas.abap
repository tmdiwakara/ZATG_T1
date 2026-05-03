CLASS zcl_atg_date_format DEFINITION
   PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    CLASS-METHODS format_date
      IMPORTING
        iv_date     TYPE sydate
      RETURNING
        VALUE(rv_format) TYPE string.
ENDCLASS.

CLASS zcl_atg_date_format IMPLEMENTATION.

  METHOD format_date.
    DATA: lv_day   TYPE c LENGTH 2,
          lv_month TYPE c LENGTH 3,
          lv_year  TYPE c LENGTH 4.

    DATA: lv_month_num TYPE i.

    lv_day = iv_date+6(2).
    lv_month_num = iv_date+4(2).
    lv_year = iv_date(4).

    CASE lv_month_num.
      WHEN 1.  lv_month = 'JAN'.
      WHEN 2.  lv_month = 'FEB'.
      WHEN 3.  lv_month = 'MAR'.
      WHEN 4.  lv_month = 'APR'.
      WHEN 5.  lv_month = 'MAY'.
      WHEN 6.  lv_month = 'JUN'.
      WHEN 7.  lv_month = 'JUL'.
      WHEN 8.  lv_month = 'AUG'.
      WHEN 9.  lv_month = 'SEP'.
      WHEN 10. lv_month = 'OCT'.
      WHEN 11. lv_month = 'NOV'.
      WHEN 12. lv_month = 'DEC'.
      WHEN OTHERS. lv_month = '???'.
    ENDCASE.

    rv_format = |{ lv_day }-{ lv_month }-{ lv_year }|.
  ENDMETHOD.

ENDCLASS.

