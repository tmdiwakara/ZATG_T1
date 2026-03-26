CLASS lhc_hrminimaster DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR hrminimaster RESULT result.

    METHODS create FOR MODIFY
      IMPORTING entities FOR CREATE hrminimaster.

    METHODS read FOR READ
      IMPORTING keys FOR READ hrminimaster RESULT result.

    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK hrminimaster.

ENDCLASS.

CLASS lhc_hrminimaster IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD create.
*&---------------------------------------------------------------------*
*& Method CREATE                                                       *
*&---------------------------------------------------------------------*
*& Title        :  ATG Employee data from Oracle HCMS to S4
*& Item Ref     :  RICEF MDG_MDA-IB-I0043
*& Date         :  18/06/2025
*& Author       :  Sharmaan Fakhir / TM6750
*& Description  :
*& CSV file is send in batch mode which will contain all create, update
*& and manager assign of employees. The create method will handle all
*& these scenarios.
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& 18/06/2025   Sharmaan F    DS4K902100  Initial Development          *
*&---------------------------------------------------------------------*

    TYPES: ltt_data TYPE zcl_mda_hrminimaster=>gtt_minimaster.

    "get instance of helper class
    DATA(lo_minimaster) = NEW zcl_mda_hrminimaster( )->get_instance( ).

    DATA(lt_data) = CORRESPONDING ltt_data( entities ).

    lo_minimaster->gv_record_lines = lines( lt_data ).

    "determine records for create and update
    lo_minimaster->determine_data_operation(
      EXPORTING
        it_data      = lt_data
      IMPORTING
        et_to_create = DATA(lt_create)
        et_to_update = DATA(lt_update)
    ).

    "create employee
    IF lt_create IS NOT INITIAL.
      lo_minimaster->create_employee( lt_create ).
    ENDIF.

    "update employee
    IF lt_update IS NOT INITIAL.
      lo_minimaster->update_employee( lt_update ).
    ENDIF.



  ENDMETHOD.

  METHOD read.
*&---------------------------------------------------------------------*
*& Method READ                                                         *
*&---------------------------------------------------------------------*
*& Title        :  ATG Employee data from Oracle HCMS to S4
*& Item Ref     :  RICEF MDG_MDA-IB-I0043
*& Date         :  18/06/2025
*& Author       :  Sharmaan Fakhir / TM6750
*& Description  :
*& In Unmanaged scenario READ operation must be implemented manually.
*& Although not used for this development READ implemented to avoid ATC
*& check errors
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& 18/06/2025   Sharmaan F    DS4K902100  Initial Development          *
*&---------------------------------------------------------------------*

    SELECT FROM z_r_mda_hrminimaster AS db
     INNER JOIN @keys AS key ON db~employeenumber = key~employeenumber
     FIELDS db~*
     INTO TABLE @DATA(lt_minimaster).
    IF sy-subrc <> 0.
      CLEAR lt_minimaster.
    ENDIF.

    LOOP AT keys ASSIGNING FIELD-SYMBOL(<lf_key>).

*     SELECT SINGLE FROM z_r_mda_hrminimaster FIELDS * where employeenumber =  @<lf_key>-%key-EmployeeNumber into @data(ls_minimaster).

      TRY.
          DATA(ls_minimaster) = VALUE #( lt_minimaster[ employeenumber = <lf_key>-employeenumber ] ).
          APPEND VALUE #( BASE CORRESPONDING #( ls_minimaster ) %tky = <lf_key>-%tky ) TO result.

        CATCH cx_sy_itab_line_not_found.
          APPEND VALUE #( %tky = <lf_key>-%tky %fail = VALUE #( cause = if_abap_behv=>cause-not_found ) ) TO  failed-hrminimaster.
      ENDTRY.

    ENDLOOP.

    SORT result BY employeenumber.
    DELETE ADJACENT DUPLICATES FROM result COMPARING employeenumber.


  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.

ENDCLASS.

CLASS lcl_sc_z_r_mda_hrminimaster DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS finalize REDEFINITION.

    METHODS check_before_save REDEFINITION.

    METHODS save REDEFINITION.

    METHODS cleanup REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lcl_sc_z_r_mda_hrminimaster IMPLEMENTATION.

  METHOD finalize.



  ENDMETHOD.

  METHOD check_before_save.

  ENDMETHOD.

  METHOD save.
*&---------------------------------------------------------------------*
*& Method SAVE                                                         *
*&---------------------------------------------------------------------*
*& Title        :  ATG Employee data from Oracle HCMS to S4
*& Item Ref     :  RICEF MDG_MDA-IB-I0043
*& Date         :  18/06/2025
*& Author       :  Sharmaan Fakhir / TM6750
*& Description  :
*& Since all create, update and manager assign wrapper FM's called in
*& create where the commit happens in separate LUW, save method is only
*& used to save application log details gathered.
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& 18/06/2025   Sharmaan F    DS4K902100  Initial Development          *
*&---------------------------------------------------------------------*

    "save application log details
    DATA(lo_minimaster) = NEW zcl_mda_hrminimaster( )->get_instance( ).
    lo_minimaster->save_appl_log( ).

    "send conidated email for errors
    lo_minimaster->send_email( ).


  ENDMETHOD.

  METHOD cleanup.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
