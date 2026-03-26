CLASS lsc_z_r_refx_cashflow_simu DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_refx_cashflow_simu IMPLEMENTATION.

  METHOD save_modified.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_cashflow DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR cashflow RESULT result.

    METHODS getcashflow FOR MODIFY
      IMPORTING keys FOR ACTION cashflow~getcashflow RESULT result.
    METHODS terminatecontract FOR MODIFY
      IMPORTING keys FOR ACTION cashflow~terminatecontract RESULT result.

ENDCLASS.

CLASS lhc_cashflow IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD getcashflow.
    DATA:ls_response TYPE z_a_refx_cashflow_simu_out,
         ls_cashflow TYPE z_a_refx_cashflow_det,
         lt_cashflow TYPE TABLE OF z_a_refx_cashflow_det.


    zcl_refx_cashflow_t2=>get_cashflow_details( EXPORTING
                                                  iv_companycode = keys[ 1 ]-%param-companycode
                                                  iv_offerid    =  keys[ 1 ]-%param-offerid
                                                  iv_contractid = keys[ 1 ]-%param-contractid
                                                IMPORTING et_cashflow = lt_cashflow ).


    IF lt_cashflow IS NOT INITIAL.
      ls_response-syncstatus = 'Cashflow simulation - Success'.
    ELSE.
      ls_response-syncstatus = 'Cashflow simulation - Failure'.
      ls_response-SyncFailedDetail = 'Unable to fetch the cashflow'.
    ENDIF.

    result = VALUE #( (  %cid = keys[ 1 ]-%cid   %param = VALUE #( offerid = keys[ 1 ]-%param-offerid contractid = keys[ 1 ]-%param-contractid
                                                                                                           SyncStatus       = ls_Response-SyncStatus
                                                                                                           SyncFailedDetail = ls_Response-SyncFailedDetail
                                                                                                          _cashflowdetail   = CORRESPONDING #( lt_cashflow )  ) ) ).

  ENDMETHOD.

  METHOD TerminateContract.
    DATA:ls_input    TYPE z_a_refx_termination_in,
         ls_response TYPE z_a_refx_cashflow_simu_out,
         lt_cashflow TYPE TABLE OF z_a_refx_cashflow_det,
         lt_charges  TYPE TABLE of z_a_refx_termination_charge,
         lv_error    TYPe string.

MOVE-CORRESPONDING keys[ 1 ]-%param-_chargedetails to lt_charges.
zcl_refx_i0008_utility=>terminate_contract( EXPORTING iv_bukrs = keys[ 1 ]-%param-companycode
                                                      iv_recnnr = keys[ 1 ]-%param-ContractId
                                                      iv_termdate = keys[ 1 ]-%param-TerminateDate
                                                      iv_testmode = keys[ 1 ]-%param-TerminateActive
                                                      it_charges  = lt_Charges
                                            IMPORTING et_cashflow = lt_cashflow
                                                      ev_error    = lv_Error ).



  IF lt_cashflow IS NOT INITIAL.
      ls_response-syncstatus = 'Contract Termination - Success'.
    ELSE.
      ls_response-syncstatus = 'Contract Termination - Failure'.
      ls_response-SyncFailedDetail = lv_error.
    ENDIF.

    result = VALUE #( (  %cid = keys[ 1 ]-%cid   %param = VALUE #( offerid = keys[ 1 ]-%param-offerid contractid = keys[ 1 ]-%param-contractid
                                                                                                           SyncStatus       = ls_Response-SyncStatus
                                                                                                           SyncFailedDetail = ls_Response-SyncFailedDetail
                                                                                                          _cashflowdetail   = CORRESPONDING #( lt_cashflow )  ) ) ).
  ENDMETHOD.

ENDCLASS.

*"* use this source file for the definition and implementation of
*"* local helper classes, interface definitions and type
*"* declarations
