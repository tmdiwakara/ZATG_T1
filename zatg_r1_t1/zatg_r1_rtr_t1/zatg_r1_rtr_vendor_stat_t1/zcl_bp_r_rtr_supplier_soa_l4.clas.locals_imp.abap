CLASS lhc_z_r_rtr_supplier_soa_l4 DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR z_r_rtr_supplier_soa_l4 RESULT result.

    METHODS printsupplierpdf FOR MODIFY
      IMPORTING keys FOR ACTION z_r_rtr_supplier_soa_l4~printsupplierpdf RESULT result.
    METHODS printsupplierexcel FOR MODIFY
      IMPORTING keys FOR ACTION z_r_rtr_supplier_soa_l4~printsupplierexcel RESULT result.

ENDCLASS.

CLASS lhc_z_r_rtr_supplier_soa_l4 IMPLEMENTATION.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD printsupplierpdf.

    DATA: lt_out   TYPE STANDARD TABLE OF z_ce_rtr_cust_correspondence,
          lt_param TYPE TABLE OF zrtrsupplierparam_s.

    lt_param = CORRESPONDING #( keys[ 1 ]-%param-formdata  ).
    DATA(lo_printform)  =  NEW zcl_rtr_supplier_corr_print( ).
    lo_printform->get_adobepdf(
    EXPORTING
     it_param =  lt_param
     IMPORTING
     ev_pdf = DATA(lv_pdf)
    ).

    result = VALUE #( ( %cid = keys[ 1 ]-%cid %param = VALUE #( filestream = lv_pdf ) ) ) .

  ENDMETHOD.

  METHOD printsupplierexcel.
    DATA: lt_out   TYPE STANDARD TABLE OF z_ce_rtr_cust_correspondence,
          lt_param TYPE TABLE OF zrtrsupplierparam_s.
    lt_param = CORRESPONDING #( keys[ 1 ]-%param-formdata  ).

    DATA(lo_printform)  =  NEW zcl_rtr_supplier_corr_print( ).
    lo_printform->get_excel(
    EXPORTING
    it_param = lt_param
    IMPORTING
    ev_pdf = DATA(lv_pdf)
    ).

    result = VALUE #( ( %cid = keys[ 1 ]-%cid %param = VALUE #( filestream = lv_pdf ) ) ) .

  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_r_rtr_supplier_soa_l4 DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_rtr_supplier_soa_l4 IMPLEMENTATION.

  METHOD save_modified.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
