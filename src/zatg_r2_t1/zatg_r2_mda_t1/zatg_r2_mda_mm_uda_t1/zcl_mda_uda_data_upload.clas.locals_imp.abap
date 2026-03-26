CLASS lhc_udaupload DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR udaupload RESULT result.

    METHODS create FOR MODIFY
      IMPORTING entities FOR CREATE udaupload.

    METHODS read FOR READ
      IMPORTING keys FOR READ udaupload RESULT result.

    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK udaupload.

ENDCLASS.

CLASS lhc_udaupload IMPLEMENTATION.

  METHOD get_instance_authorizations.
    RETURN.
  ENDMETHOD.

  METHOD create.
    DATA ls_uda_details TYPE z_i_mda_uda_data_upload.

    " Decode Excel string
    DATA(ls_entity) = VALUE #( entities[ 1 ] OPTIONAL ).
    ls_uda_details = CORRESPONDING #( ls_entity ).

    " Get instance
    DATA(lo_uda_util_inst) = zcl_mda_uda_data_upld_util=>get_instance( ).

    " UDA Upload
    IF ls_uda_details-UploadUda = abap_true.
      lo_uda_util_inst->create_uda( EXPORTING ls_upload_details       = ls_uda_details
                                    IMPORTING ev_log_base64           = DATA(lv_upload_log)
                                              ev_uda_table_upd_status = DATA(lv_table_upd_status)
                                              ev_no_data_exist        = DATA(lv_no_data) ).

    " UDA Deletion
    ELSEIF ls_uda_details-DeleteUda = abap_true.
      lo_uda_util_inst->delete_uda( EXPORTING ls_upload_details       = ls_uda_details
                                    IMPORTING ev_log_base64           = lv_upload_log
                                              ev_uda_table_upd_status = lv_table_upd_status
                                              ev_no_data_exist        = lv_no_data ).
    ENDIF.

    " Log the upload and deletion status
    IF lv_upload_log IS NOT INITIAL.
      mapped-udaupload = VALUE #( ( %cid    = ls_entity-%cid
                                    uuid    = ls_entity-uuid ) ).
      zcl_mda_uda_data_upld_util=>gv_string = lv_upload_log.
      reported-udaupload = VALUE #(
          ( %cid    = ls_entity-%cid
            uuid    = ls_entity-uuid
            %msg    = new_message_with_text( text     = 'Upload Failed. Please check the log details'
                                             severity = if_abap_behv_message=>severity-error ) ) ).
    ELSEIF lv_table_upd_status IS NOT INITIAL.
      mapped-udaupload = VALUE #( ( %cid    = ls_entity-%cid
                                    uuid    = ls_entity-uuid ) ).
      reported-udaupload = VALUE #(
          ( %cid    = ls_entity-%cid
            uuid    = ls_entity-uuid
            %msg    = new_message_with_text( text     = 'Table Update Failed'
                                             severity = if_abap_behv_message=>severity-error ) ) ).
    ELSEIF lv_no_data IS NOT INITIAL.
      reported-udaupload = VALUE #(
          ( %cid    = ls_entity-%cid
            uuid    = ls_entity-uuid
            %msg    = new_message_with_text( text     = lv_no_data
                                             severity = if_abap_behv_message=>severity-success ) ) ).
    ELSE.
      reported-udaupload = VALUE #(
          ( %cid    = ls_entity-%cid
            uuid    = ls_entity-uuid
            %msg    = new_message_with_text( text     = 'Upload successful'
                                             severity = if_abap_behv_message=>severity-success ) ) ).
    ENDIF.
  ENDMETHOD.

  METHOD read.
    RETURN.
  ENDMETHOD.

  METHOD lock.
    RETURN.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_i_mda_uda_data_upload DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS finalize REDEFINITION.

    METHODS check_before_save REDEFINITION.

    METHODS save REDEFINITION.

    METHODS cleanup REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_i_mda_uda_data_upload IMPLEMENTATION.

  METHOD finalize.
    RETURN.
  ENDMETHOD.

  METHOD check_before_save.
    RETURN.
  ENDMETHOD.

  METHOD save.
    RETURN.
  ENDMETHOD.

  METHOD cleanup.
    RETURN.
  ENDMETHOD.

  METHOD cleanup_finalize.
    RETURN.
  ENDMETHOD.

ENDCLASS.
