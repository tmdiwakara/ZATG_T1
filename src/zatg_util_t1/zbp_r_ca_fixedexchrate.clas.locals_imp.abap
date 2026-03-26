CLASS lhc_z_r_ca_fixedexchrate DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR z_r_ca_fixedexchrate RESULT result.
    METHODS check_entries FOR VALIDATE ON SAVE
      IMPORTING keys FOR z_r_ca_fixedexchrate~check_entries.

ENDCLASS.

CLASS lhc_z_r_ca_fixedexchrate IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD check_entries.
    READ ENTITIES OF z_r_ca_fixedexchrate IN LOCAL MODE
          ENTITY z_r_ca_fixedexchrate
          ALL FIELDS WITH
          VALUE #( FOR ls_key IN keys ( %key = ls_key-%key ) )

          RESULT DATA(lt_result)
          FAILED DATA(ls_failed)
          REPORTED DATA(ls_reported).

    LOOP AT lt_result INTO DATA(ls_result).

      SELECT fsh_season, fcurr, tcurr, gdatu, bisdat
        FROM zca_mfer
        WHERE fsh_season = @ls_result-season
           AND fcurr = @ls_result-fromcurrency
           AND tcurr = @ls_result-tocurrency
           AND gdatu = @ls_result-validfromdate
           AND bisdat = @ls_result-validtodate
           INTO TABLE @DATA(lt_mfer)
           .
      IF sy-subrc = 0.
        reported-z_r_ca_fixedexchrate = VALUE #( ( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-success  text = |An exchange rate is already exist for te same season, currncy and validity period| ) ) ).
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
