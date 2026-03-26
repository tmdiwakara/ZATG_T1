*&---------------------------------------------------------------------*
*& Enhancement MDA_I0013 - Behavior class                              *
*&---------------------------------------------------------------------*
*& Title        :  Material Master inbound integration from EDI
*& Item Ref     :  MDA_I0013
*& Date         :  26/05/2025
*& Author       :  Ishara Maduranga/TM6753
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& mm/dd/yyyy   Xxxxxxxxxx    XXXXXXXXX   XXXXXXXXXXXXXXXXXXXXXXXXXXXXX*
*&---------------------------------------------------------------------*
CLASS lhc_MatBand DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR MatBand RESULT result.

    METHODS Process_Staging FOR MODIFY
      IMPORTING keys FOR ACTION MatBand~Process_Staging.

    METHODS upload_excel FOR MODIFY
      IMPORTING keys FOR ACTION MatBand~upload_excel.

    METHODS CheckMandatoryFields FOR DETERMINE ON MODIFY
      IMPORTING keys FOR MatBand~CheckMandatoryFields.

    METHODS dataValidate FOR VALIDATE ON SAVE
      IMPORTING keys FOR MatBand~dataValidate.

ENDCLASS.

CLASS lhc_MatBand IMPLEMENTATION.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD Process_Staging.
    DATA: lt_material_brand  TYPE TABLE FOR READ RESULT z_r_mda_mat_brand,
          lt_material        TYPE TABLE OF z_r_mda_mat_brand,
          lt_material_return TYPE TABLE OF z_r_mda_mat_brand,
          lt_update          TYPE TABLE FOR UPDATE z_r_mda_mat_brand.

*Read the material brand staging table to get the material brand data
    READ ENTITIES OF z_r_mda_mat_brand IN LOCAL MODE
        ENTITY MatBand
         ALL FIELDS
          WITH CORRESPONDING #(  Keys )
          RESULT lt_material_brand.
*        RESULT DATA(MatBands).

    " Check if read operation was successful
    IF failed-matband IS NOT INITIAL.
      " Handle read failures
      LOOP AT keys ASSIGNING FIELD-SYMBOL(<ls_key>).
        APPEND VALUE #( %tky = <ls_key>-%tky
                       %msg = new_message_with_text(
                         severity = if_abap_behv_message=>severity-error
                         text = 'Failed to read EDI material brand data' )
                     ) TO reported-matband.
      ENDLOOP.
      RETURN.
    ENDIF.



    lt_material = CORRESPONDING #( lt_material_brand ) .

*    IF MatBands IS NOT INITIAL.
**      DATA(lt_material_brand) = MatBands[].
*      lt_material_brand = MatBands[].
*    ENDIF.

*Create Change request

    DATA lo_wrapper_crdup  TYPE REF TO zcl_mda_ediduplicate_check.
    DATA: c_v_cr_id        TYPE zcr_number.
*    DATA: gv_crequest_type TYPE char8,
*          gv_cr_desc       TYPE char60.
*
*    gv_crequest_type =  'Z2AR01'.
*    gv_cr_desc = 'CREATE ARTICLE VIA EDI'.

    CREATE OBJECT lo_wrapper_crdup.

    IF lo_wrapper_crdup IS BOUND.

*      lo_wrapper_crdup->change_request( EXPORTING
*                                      iv_crequest_type = gv_crequest_type
*                                      iv_cr_desc = gv_cr_desc
*                                     IMPORTING
*                                      ev_v_cr_id = c_v_cr_id ).

      lo_wrapper_crdup->run_duplicate( EXPORTING
                                      lv_v_cr_id = c_v_cr_id
                                      it_artical_data = lt_material
                                      IMPORTING
                                      et_message = DATA(lt_message)
                                      et_return  = lt_material_return ).
    ELSE.
      " Handle case where wrapper object could not be created
      LOOP AT keys ASSIGNING FIELD-SYMBOL(<ls_key_wrapper>).
        APPEND VALUE #( %tky = <ls_key_wrapper>-%tky
                       %msg = new_message_with_text(
                         severity = if_abap_behv_message=>severity-error
                         text = 'Failed to initialize duplicate check wrapper' )
                     ) TO reported-matband.
      ENDLOOP.
      RETURN.
    ENDIF.

    IF lt_material_return IS NOT INITIAL.

      LOOP AT lt_material_return ASSIGNING FIELD-SYMBOL(<ls_mat_return>).
        APPEND VALUE #(
                       %tky-ProductStandardID = <ls_mat_return>-ProductStandardID
                       %tky-VendorProductNumber = <ls_mat_return>-VendorProductNumber
                       %tky-SupplierId = <ls_mat_return>-SupplierId
                       %tky-FileLineItemNo = <ls_mat_return>-FileLineItemNo
                       %tky-HeaderVersionNumber = <ls_mat_return>-HeaderVersionNumber
                       ProcessingStatus = <ls_mat_return>-ProcessingStatus
                       ProcessingStatusText = <ls_mat_return>-ProcessingStatusText
                       ProcesseDate = sy-datum
                       ProcessedTime = sy-uzeit
                       ProductOldID = <ls_mat_return>-ProductOldID
                       ) TO lt_update.
      ENDLOOP.

      IF lt_update IS NOT INITIAL.
        MODIFY ENTITIES OF z_r_mda_mat_brand IN LOCAL MODE
          ENTITY MatBand
        UPDATE FIELDS ( ProductOldID ProcessingStatus ProcessingStatusText ProcesseDate ProcessedTime )
        WITH lt_update
        FAILED DATA(lv_update_failed)
        REPORTED DATA(lv_update_reported).

        " Handle update failures
        IF lv_update_failed-matband IS NOT INITIAL.
          APPEND LINES OF lv_update_failed-matband TO failed-matband.
          APPEND LINES OF lv_update_reported-matband TO reported-matband.
        ELSE.
          " Add success messages for successfully processed records
          LOOP AT lt_update ASSIGNING FIELD-SYMBOL(<ls_updated>).
              APPEND VALUE #( %tky = <ls_updated>-%tky
                             %msg = new_message_with_text(
                               severity = if_abap_behv_message=>severity-success
                               text = 'EDI brand Duplicate Check processed successfully' )
                           ) TO reported-matband.
          ENDLOOP.
        ENDIF.
      ENDIF.

    ENDIF.



  ENDMETHOD.

  METHOD upload_excel.
  ENDMETHOD.

  METHOD CheckMandatoryFields.
  ENDMETHOD.

  METHOD dataValidate.
*    READ ENTITIES OF z_r_mda_mat_brand IN LOCAL MODE
*        ENTITY MatBand
*          FIELDS ( Product )
*          WITH CORRESPONDING #(  Keys )
*        RESULT DATA(MatBands).
*
*    SELECT *
*    FROM @matbands AS mat
*    INNER JOIN z_r_mda_mat_brand AS root ON root~SupplierId = mat~SupplierId  AND root~VendorProductNumber = mat~VendorProductNumber AND
*               root~HeaderDateandTime = mat~HeaderDateandTime AND mat~HeaderVersionNumber < root~HeaderVersionNumber
*    INTO TABLE @DATA(lt_materialbrand).
*
*    LOOP AT lt_materialbrand ASSIGNING FIELD-SYMBOL(<ls_mat>).
*      APPEND VALUE #( %tky = <ls_mat>-mat-%tky ) TO failed-matband.
*    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_Z_R_MDA_MAT_BRAND DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_Z_R_MDA_MAT_BRAND IMPLEMENTATION.

  METHOD save_modified.

    DATA : lt_materialbrand       TYPE STANDARD TABLE OF ztmda_mat_brand,
           lr_SupplierId          TYPE RANGE OF ztmda_mat_brand-zlifnr,
           lr_VendorProductNumber TYPE RANGE OF ztmda_mat_brand-zidnlf,
           lr_HeaderDateandTime   TYPE RANGE OF ztmda_mat_brand-zheaderdt.

    IF create IS NOT INITIAL.
      lt_materialbrand = CORRESPONDING #( create-matband MAPPING FROM ENTITY ).

      SELECT root~SupplierId, root~VendorProductNumber, root~HeaderDateandTime, root~HeaderVersionNumber
*      FROM z_r_mda_mat_brand AS root
      FROM z_i_mda_mat_brand AS root

      FOR ALL ENTRIES IN @lt_materialbrand
      WHERE SupplierId          = @lt_materialbrand-zlifnr AND
            VendorProductNumber = @lt_materialbrand-zidnlf AND
            HeaderDateandTime   = @lt_materialbrand-zheaderdt
      INTO TABLE @DATA(lt_deletelist).

      IF lt_deletelist IS NOT INITIAL.
        LOOP AT lt_deletelist ASSIGNING FIELD-SYMBOL(<lf_deletelist>).
          READ TABLE lt_materialbrand ASSIGNING FIELD-SYMBOL(<lf_materialentity>) WITH KEY zlifnr = <lf_deletelist>-SupplierId
                                                                                           zidnlf = <lf_deletelist>-VendorProductNumber
                                                                                           zheaderdt = <lf_deletelist>-HeaderDateandTime.
          IF sy-subrc IS INITIAL.
            IF <lf_deletelist>-HeaderVersionNumber < <lf_materialentity>-zversion.

              lr_SupplierId = VALUE #( FOR SupplierId IN lt_deletelist
                                 ( sign = 'I'
                                   option ='EQ'
                                   low = <lf_deletelist>-SupplierId )
                                 ).

              lr_VendorProductNumber = VALUE #( FOR VendorProductNumber IN lt_deletelist
                                 ( sign = 'I'
                                   option ='EQ'
                                   low = <lf_deletelist>-VendorProductNumber )
                                 ).

              lr_HeaderDateandTime = VALUE #( FOR HeaderDateandTime IN lt_deletelist
                                  ( sign = 'I'
                                    option ='EQ'
                                    low = <lf_deletelist>-HeaderDateandTime )
                                  ).

              DELETE FROM ztmda_mat_brand WHERE zlifnr IN @lr_SupplierId AND zidnlf IN @lr_VendorProductNumber AND zheaderdt IN @lr_HeaderDateandTime.
            ENDIF.
          ENDIF.
        ENDLOOP.
      ENDIF.
    ENDIF.

  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
