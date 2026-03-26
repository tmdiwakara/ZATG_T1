CLASS lhc_returncancel DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR returncancel RESULT result.
    METHODS modifyecomcanc FOR MODIFY
      IMPORTING keys FOR ACTION returncancel~modifyecomcanc RESULT result.

ENDCLASS.

CLASS lhc_returncancel IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD modifyecomcanc.
    LOOP AT keys INTO DATA(ls_keys).
      DATA(lv_id) = ls_keys-%param-externalcancelid.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_r_otc_return_cancel DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_r_otc_return_cancel IMPLEMENTATION.

  METHOD save_modified.
    DATA: lt_final_data TYPE STANDARD TABLE OF zotc_ecomcanc.
    DATA(lt_create) = create-returncancel.

    SELECT FROM i_salesdocument AS vbkd
     INNER JOIN i_salesdocumentitem AS vbap
             ON vbkd~salesdocument = vbap~salesdocument
     INNER JOIN i_deliverydocumentitem AS lips
             ON lips~referencesddocument = vbkd~salesdocument
     INNER JOIN @lt_create AS data
             ON data~externalcancelid = vbkd~purchaseorderbycustomer
         FIELDS vbkd~salesdocument, vbkd~salesdocumenttype, vbap~salesdocumentitem, lips~deliverydocument, vbkd~purchaseorderbycustomer
           INTO TABLE @DATA(lt_data) PRIVILEGED ACCESS.
    IF sy-subrc EQ 0.

      SORT lt_data BY salesdocument salesdocumentitem deliverydocument salesdocumenttype.
      DELETE ADJACENT DUPLICATES FROM lt_data COMPARING salesdocument salesdocumentitem deliverydocument salesdocumenttype.
      DATA lv_timestamp TYPE timestampl. " Long format timestamp
      GET TIME STAMP FIELD lv_timestamp.
      lt_final_data = VALUE #( FOR ls_data IN lt_data
                               (
                                 sales_order        = ls_data-salesdocument
                                 order_type         = ls_data-salesdocumenttype
                                 line_item          = ls_data-salesdocumentitem
                                 outbound_delivery  = ls_data-deliverydocument
                                 external_cancel_id = ls_data-purchaseorderbycustomer
                                 cancel_status      = zcl_atg_otc_constants=>gc_otc_e0020_canc_stat_new
                                 cancel_source      = 'B'
                                 created_by         = sy-uname
                                 cancel_date        = lv_timestamp
                                 created_date       = lv_timestamp
                                 cancel_reference   = |{ ls_data-salesdocument }{ ls_data-deliverydocument }|
                                 ) ).
      IF lt_final_data IS NOT INITIAL.
        MODIFY zotc_ecomcanc FROM TABLE @lt_final_data.
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
