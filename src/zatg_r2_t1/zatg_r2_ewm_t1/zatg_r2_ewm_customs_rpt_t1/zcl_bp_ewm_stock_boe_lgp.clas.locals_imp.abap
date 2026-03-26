CLASS lhc_customhead DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR customhead RESULT result.

    METHODS create FOR MODIFY
      IMPORTING entities FOR CREATE customhead.

    METHODS update FOR MODIFY
      IMPORTING entities FOR UPDATE customhead.

    METHODS read FOR READ
      IMPORTING keys FOR READ customhead RESULT result.

    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK customhead.

    METHODS rba_customitem FOR READ
      IMPORTING keys_rba FOR READ customhead\_customitem FULL result_requested RESULT result LINK association_links.

    METHODS cba_customitem FOR MODIFY
      IMPORTING entities_cba FOR CREATE customhead\_customitem.

    METHODS uploadcreate FOR MODIFY
      IMPORTING keys FOR ACTION customhead~uploadcreate RESULT result.

    METHODS uploadexcel FOR MODIFY
      IMPORTING keys FOR ACTION customhead~uploadexcel RESULT result.
    METHODS downloadtemplate FOR MODIFY
      IMPORTING keys FOR ACTION customhead~downloadtemplate RESULT result.

ENDCLASS.

CLASS lhc_customhead IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD create.
    DATA ls_custom_head        TYPE z_c_ewm_custom_head.
    DATA ls_custom_head_update TYPE zewm_custom_head.
    DATA ls_custom_head_delete TYPE zewm_custom_head.

    " Receive the data from Front end.
    ls_custom_head = CORRESPONDING #( entities[ 1 ] ).

    " Fetch the data from DB to modify the record.
    SELECT SINGLE * FROM z_i_ewm_cust_header_data
      WHERE lgnum   = @ls_custom_head-warehousenumber
        AND dpind   = @ls_custom_head-dutypaidindicator
        AND prod    = @ls_custom_head-product
        AND ped     = @ls_custom_head-partyentitleddispose
        AND delvnum = @ls_custom_head-deliverynumber
      INTO @DATA(ls_custom_head_db).
    IF sy-subrc IS NOT INITIAL.

      " Report error to front end if no data exist for the given input.
      APPEND VALUE #(
          warehousenumber       = ls_custom_head-warehousenumber
          customreferencenumber = ls_custom_head-customreferencenumber
          customreferencetype   = ls_custom_head-customreferencetype
          dutypaidindicator     = ls_custom_head-dutypaidindicator
          product               = ls_custom_head-product
          partyentitleddispose  = ls_custom_head-partyentitleddispose
          parentguid            = ls_custom_head-parentguid
          %msg                  = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                                         text     = 'No Matching data found in database!' ) )
             TO reported-customhead.
      RETURN.
    ENDIF.

    " Delete entry
    ls_custom_head_delete = VALUE #( lgnum       = ls_custom_head_db-lgnum
                                     cust_refno  = ls_custom_head_db-custrefno
                                     cust_reftyp = ls_custom_head_db-custreftyp
                                     dp_ind      = ls_custom_head_db-dpind
                                     prod        = ls_custom_head_db-prod
                                     ped         = ls_custom_head_db-ped
                                     parent_guid = ls_custom_head_db-parentguid
                                     delv_num    = ls_custom_head_db-delvnum
                                     status      = ls_custom_head_db-status
                                     createdat   = ls_custom_head_db-createdat
                                     changedat   = ls_custom_head_db-changedat
                                     plan_qty    = ls_custom_head_db-planqty
                                     recv_qty    = ls_custom_head_db-recvqty
                                     ship_qty    = ls_custom_head_db-shipqty
                                     adj_qty     = ls_custom_head_db-adjqty
                                     avail_qty   = ls_custom_head_db-availqty
                                     buom        = ls_custom_head_db-buom
                                     createdby   = ls_custom_head_db-createdby
                                     changedby   = ls_custom_head_db-changedby ).

    " Update Entry
    DATA(lv_timestamp) = |{ cl_abap_context_info=>get_system_date( ) }{ cl_abap_context_info=>get_system_time( ) }|.
    TRY.
        DATA(lv_uuid) = cl_system_uuid=>create_uuid_x16_static( ).
      CATCH cx_uuid_error.
        " Report error to front end if no data exist for the given input.
        APPEND VALUE #( warehousenumber       = ls_custom_head-warehousenumber
                        customreferencenumber = ls_custom_head-customreferencenumber
                        customreferencetype   = ls_custom_head-customreferencetype
                        dutypaidindicator     = ls_custom_head-dutypaidindicator
                        product               = ls_custom_head-product
                        partyentitleddispose  = ls_custom_head-partyentitleddispose
                        parentguid            = ls_custom_head-parentguid
                        %msg                  = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                                                       text     = 'Parent GUID Creation Failed' ) )
               TO reported-customhead.
        RETURN.
    ENDTRY.

    ls_custom_head_update = VALUE #( lgnum       = ls_custom_head_db-lgnum
                                     cust_refno  = ls_custom_head-customreferencenumber
                                     cust_reftyp = ls_custom_head-customreferencetype
                                     dp_ind      = ls_custom_head_db-dpind
                                     prod        = ls_custom_head_db-prod
                                     ped         = ls_custom_head_db-ped
                                     parent_guid = lv_uuid
                                     delv_num    = ls_custom_head_db-delvnum
                                     status      = ls_custom_head_db-status
                                     createdat   = ls_custom_head_db-createdat
                                     changedat   = lv_timestamp
                                     plan_qty    = ls_custom_head_db-planqty
                                     recv_qty    = ls_custom_head_db-recvqty
                                     ship_qty    = ls_custom_head_db-shipqty
                                     adj_qty     = ls_custom_head_db-adjqty
                                     avail_qty   = ls_custom_head_db-availqty
                                     buom        = ls_custom_head_db-buom
                                     createdby   = ls_custom_head_db-createdby
                                     changedby   = sy-uname ).

    " Update Custom Head data.
    DATA(lo_helper_inst) = zcl_ewm_custom_upload_helper=>get_instance( ).
    DATA(lv_status) = lo_helper_inst->upload_customs_header( is_customs_head_update = ls_custom_head_update
                                                             is_customs_head_delete = ls_custom_head_delete ).
    IF lv_status = 'E'.
      " Report error to front end when update failed.
      APPEND VALUE #( warehousenumber       = ls_custom_head-warehousenumber
                      customreferencenumber = ls_custom_head-customreferencenumber
                      customreferencetype   = ls_custom_head-customreferencetype
                      dutypaidindicator     = ls_custom_head-dutypaidindicator
                      product               = ls_custom_head-product
                      partyentitleddispose  = ls_custom_head-partyentitleddispose
                      parentguid            = ls_custom_head-parentguid
                      %msg                  = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                                                     text     = 'Update Failed!' ) )
             TO reported-customhead.
    ELSE.

      " Report error to front end when update failed.
      APPEND VALUE #( warehousenumber       = ls_custom_head-warehousenumber
                      customreferencenumber = ls_custom_head-customreferencenumber
                      customreferencetype   = ls_custom_head-customreferencetype
                      dutypaidindicator     = ls_custom_head-dutypaidindicator
                      product               = ls_custom_head-product
                      partyentitleddispose  = ls_custom_head-partyentitleddispose
                      parentguid            = ls_custom_head-parentguid
                      %msg                  = new_message_with_text( severity = if_abap_behv_message=>severity-success
                                                                     text     = 'Update success!' ) )
             TO reported-customhead.

      " Success the API Call
      APPEND VALUE #( %cid                  = VALUE #( entities[ 1 ]-%cid OPTIONAL )
                      warehousenumber       = ls_custom_head-warehousenumber
                      customreferencenumber = ls_custom_head-customreferencenumber
                      customreferencetype   = ls_custom_head-customreferencetype
                      dutypaidindicator     = ls_custom_head-dutypaidindicator
                      product               = ls_custom_head-product
                      partyentitleddispose  = ls_custom_head-partyentitleddispose
                      parentguid            = ls_custom_head-parentguid ) TO mapped-customhead.
    ENDIF.
  ENDMETHOD.

  METHOD update.
  ENDMETHOD.

  METHOD read.
  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.

  METHOD rba_customitem.
  ENDMETHOD.

  METHOD cba_customitem.
  ENDMETHOD.

  METHOD uploadexcel.
    DATA ls_upload_excel TYPE z_i_ewm_upload_excel.

    DATA(ls_keys) = VALUE #( keys[ 1 ] OPTIONAL ).
    ls_upload_excel = CORRESPONDING #( ls_keys-%param ).

    " Throw error if excel string is empty.
    IF ls_upload_excel-content IS INITIAL.
      APPEND VALUE #( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                                    text     = 'No records in Excel' ) )
             TO reported-customhead.
      RETURN.
    ENDIF.

    DATA(lo_upload_util) = NEW zcl_ewm_custom_upload_util( ).

    " Validate the upload file and send back the status
    lo_upload_util->zif_ewm_custom_upload_util~upload_excel_data( CHANGING cs_excel_content = ls_upload_excel ).

    " Report success Message
    APPEND VALUE #( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-success
                                                  text     = 'Upload Successful!' ) )
           TO reported-customhead.

    " Send back the pay load
    APPEND VALUE #( %cid = ls_keys-%cid
                    %param   = CORRESPONDING #( ls_upload_excel ) ) TO result.

*    result = VALUE #(  BASE result FOR ls_resp IN lt_response ( %cid = sy-tabix
*                                                                %param = ls_resp ) ).
  ENDMETHOD.

  METHOD uploadcreate.
    DATA ls_upload_excel  TYPE z_i_ewm_upload_excel.
    DATA lv_upload_status TYPE c LENGTH 1.

    DATA(ls_keys) = VALUE #( keys[ 1 ] OPTIONAL ).
    ls_upload_excel = CORRESPONDING #( ls_keys-%param ).

    DATA(lo_upload_util) = NEW zcl_ewm_custom_upload_util( ).

    " Upload the EWM Customs data
    lo_upload_util->zif_ewm_custom_upload_util~upload_create( EXPORTING is_excel_content = ls_upload_excel
                                                              IMPORTING ev_excel_status =  ls_upload_excel-Content ).

    IF ls_upload_excel-Content is INITIAL.
      " Report Error Message
      APPEND VALUE #( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                                    text     = 'Upload Successfull' ) )
             TO reported-customhead.

    ELSE.

      " Report success Message
      APPEND VALUE #( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-success
                                                    text     = 'Upload Failed. Please check the status') )
             TO reported-customhead.

      " Send back the pay load
      APPEND VALUE #( %cid = ls_keys-%cid
                      %param   = CORRESPONDING #( ls_upload_excel ) ) TO result.

    ENDIF.
  ENDMETHOD.

  METHOD downloadtemplate.

    DATA ls_downalod_template TYPE z_i_ewm_upload_excel.

    DATA(lo_upload_util) = NEW zcl_ewm_custom_upload_util( ).
    ls_downalod_template-Content = lo_upload_util->zif_ewm_custom_upload_util~download_template(  ).

    " Send back the pay load
    APPEND VALUE #( %cid   = keys[ 1 ]-%cid
                    %param = CORRESPONDING #( ls_downalod_template ) ) TO result.

  ENDMETHOD.

ENDCLASS.

CLASS lhc_customitem DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS update FOR MODIFY
      IMPORTING entities FOR UPDATE customitem.

    METHODS read FOR READ
      IMPORTING keys FOR READ customitem RESULT result.

    METHODS rba_customhead FOR READ
      IMPORTING keys_rba FOR READ customitem\_customhead FULL result_requested RESULT result LINK association_links.

ENDCLASS.

CLASS lhc_customitem IMPLEMENTATION.

  METHOD update.
  ENDMETHOD.

  METHOD read.
  ENDMETHOD.

  METHOD rba_customhead.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_i_ewm_custom_head DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS finalize REDEFINITION.

    METHODS check_before_save REDEFINITION.

    METHODS save REDEFINITION.

    METHODS cleanup REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_i_ewm_custom_head IMPLEMENTATION.

  METHOD finalize.
  ENDMETHOD.

  METHOD check_before_save.
  ENDMETHOD.

  METHOD save.
  ENDMETHOD.

  METHOD cleanup.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
