CLASS lhc_declarationupdate DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR declarationupdate RESULT result.

    METHODS updatedeclaration FOR MODIFY
      IMPORTING keys FOR ACTION declarationupdate~updatedeclaration RESULT result.

ENDCLASS.

CLASS lhc_declarationupdate IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD updatedeclaration.
data:ls_input TYPE z_a_otc_declaration_in,
     ls_output TYPE z_a_otc_declaration_out,
     lt_output TYPE STANDARD TABLE OF z_a_otc_declaration_out.

     MOVE-CORRESPONDING keys[ 1 ]-%param to ls_input.

*BOC by TM6701 on 17.11.2025
     IF ls_input-EcomOrderNo IS NOT INITIAL.
       SELECT lips~DeliveryDocument
         FROM I_SalesDocument AS vbkd
         INNER JOIN I_DeliveryDocumentItem AS lips
         ON vbkd~SalesDocument = lips~ReferenceSDDocument
         WHERE vbkd~PurchaseOrderByCustomer = @ls_input-EcomOrderNo
         INTO TABLE @DATA(lt_delvdoc_detl).
       IF sy-subrc = 0.
         READ TABLE lt_delvdoc_detl ASSIGNING FIELD-SYMBOL(<lf_delvdoc>) INDEX 1.
         IF sy-subrc = 0.
           ls_input-deliverydocument = <lf_delvdoc>-DeliveryDocument.
         ENDIF.
       ENDIF.
     ENDIF.
*EOC by TM6701 on 17.11.2025

     zcl_otc_declration_set=>get_instance( )->process_interface( EXPORTING is_input = ls_input
                                                                 IMPORTING es_output = ls_output ).
APPEND ls_output to lt_output.

result = VALUE #( (  %cid =  keys[ 1 ]-%cid %param = ls_output ) ).

  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_r_otc_declaration_upd DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_otc_declaration_upd IMPLEMENTATION.

  METHOD save_modified.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
