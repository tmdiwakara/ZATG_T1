CLASS zcl_ecom_canc_log DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    CONSTANTS: BEGIN OF gc_severity,
                 info    TYPE c VALUE 'I',
                 warning TYPE c VALUE 'W',
                 error   TYPE c VALUE 'E',
                 success TYPE c VALUE 'S',
                 fatal   TYPE c VALUE 'F',
               END OF gc_severity.
    CLASS-METHODS: add_log IMPORTING iv_ref      TYPE zchar20
                                     iv_severity TYPE c
                                     iv_descr    TYPE string,
      get_next_id IMPORTING iv_ref           TYPE zchar20
                  RETURNING VALUE(rv_log_id) TYPE int4.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_ecom_canc_log IMPLEMENTATION.
  METHOD add_log.

    DATA: ls_log_data   TYPE zotc_ecomcanclog,
          lt_create_log TYPE TABLE FOR CREATE z_c_otc_ecomcancellog.

    ls_log_data-cancel_reference = iv_ref.
    ls_log_data-log_id = get_next_id( iv_ref ).
    ls_log_data-log_description = iv_descr.
    ls_log_data-severity = iv_severity.
    ls_log_data-created_by = sy-uname.
    ls_log_data-last_changed_by = sy-uname.

    GET TIME STAMP FIELD ls_log_data-created_date.
    GET TIME STAMP FIELD ls_log_data-last_changed_at.

    INSERT INTO zotc_ecomcanclog VALUES @ls_log_data ."#EC CI_SUBRC


*    APPEND INITIAL LINE TO lt_create_log ASSIGNING FIELD-SYMBOL(<lf_create_log>).
*    <lf_create_log>-cancelreference = iv_ref.
*    <lf_create_log>-%control-cancelreference = if_abap_behv=>mk-on.
*    <lf_create_log>-logid = get_next_id( iv_ref = iv_ref ).
*    <lf_create_log>-%control-logid = if_abap_behv=>mk-on.
*    <lf_create_log>-logdescription = iv_descr.
*    <lf_create_log>-%control-logdescription = if_abap_behv=>mk-on.
*    <lf_create_log>-severity = iv_severity.
*    <lf_create_log>-%control-severity = if_abap_behv=>mk-on.
*
*    <lf_create_log>-%cid = sy-tabix.
*
*    MODIFY ENTITIES OF z_c_otc_ecomcancellog
*    ENTITY cancellog
*    CREATE FROM  lt_create_log
*    MAPPED DATA(lt_cancel_map)
*    FAILED DATA(lt_cancel_fail)
*    REPORTED DATA(lt_cancel_rep).
*
*    COMMIT ENTITIES BEGIN
*        RESPONSE OF z_c_otc_ecomcancellog
*        FAILED DATA(lt_commit_failed).
*    COMMIT ENTITIES END.

  ENDMETHOD.

  METHOD get_next_id.
    SELECT MAX( log_id ) FROM zotc_ecomcanclog WHERE cancel_reference = @iv_ref INTO  @rv_log_id. "#EC CI_SUBRC
    rv_log_id = rv_log_id + 1.
  ENDMETHOD.

ENDCLASS.
