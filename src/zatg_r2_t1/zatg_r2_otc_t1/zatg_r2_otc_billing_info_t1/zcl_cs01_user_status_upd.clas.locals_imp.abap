CLASS lhc_userstatus DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR userstatus RESULT result.
    METHODS validateservicedoc FOR VALIDATE ON SAVE
      IMPORTING keys FOR userstatus~validateservicedoc.

ENDCLASS.

CLASS lhc_userstatus IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD validateservicedoc.
    DATA: lv_objnr       TYPE i_servicedocument-servicedocumentuuid,
          lv_user_status TYPE c LENGTH 5,
          lv_stonr       TYPE n LENGTH 2,
          ls_return      TYPE bapiret2.
    READ ENTITIES OF z_i_cs01_user_status_upd IN LOCAL MODE
      ENTITY userstatus
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(lt_result)
      REPORTED DATA(ls_reported)
      FAILED DATA(lt_failed).

    IF lt_result IS NOT INITIAL.
      DATA(lv_doc) = VALUE #( lt_result[ 1 ]-servicedocument ).
      lv_user_status = VALUE #( lt_result[ 1 ]-userstatus ).
      SELECT SINGLE FROM i_servicedocument WITH PRIVILEGED ACCESS
      FIELDS servicedocumentuuid
          WHERE servicedocument = @lv_doc
          INTO @lv_objnr.

      zcl_cs01_fact_crm_status_chang=>create_instance( )->zcs_fm_crm_status_change_exter(
        EXPORTING
          client      = sy-mandt
          objnr       = lv_objnr
          user_status = lv_user_status
        IMPORTING
          stonr       = lv_stonr
          return      = ls_return
      ).

      IF ls_return-type EQ 'E'.
        failed-userstatus = VALUE #( BASE failed-userstatus ( %key-servicedocument = lv_doc ) ).
        reported-userstatus = VALUE #( BASE reported-userstatus ( %key-servicedocument = lv_doc
                                                                  %msg = new_message(
                                                                           id       = ls_return-id
                                                                           number   = ls_return-number
                                                                           severity = if_abap_behv_message=>severity-error
                                                                           v1       = lv_user_status"ls_return-message_v1
                                                                           v2       = ls_return-message_v2
                                                                           v3       = ls_return-message_v3
                                                                           v4       = ls_return-message_v4
                                                                         ) ) ).
      ENDIF.
    ENDIF.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_z_i_cs01_user_status_upd DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_z_i_cs01_user_status_upd IMPLEMENTATION.

  METHOD save_modified.
    DATA: lv_objnr       TYPE i_servicedocument-servicedocumentuuid,
          lv_user_status TYPE c LENGTH 5,
          lv_stonr       TYPE n LENGTH 2,
          ls_return      TYPE bapiret2.

    DATA(ls_service_doc) = update-userstatus[ 1 ].
    SELECT SINGLE FROM i_servicedocument WITH PRIVILEGED ACCESS
    FIELDS servicedocumentuuid
          WHERE servicedocument = @ls_service_doc-servicedocument
          INTO @lv_objnr.
    lv_user_status = ls_service_doc-userstatus.

    zcl_cs01_fact_crm_status_chang=>create_instance( )->zcs_fm_crm_status_change_exter(
        EXPORTING
          client      = sy-mandt
          objnr       = lv_objnr
          user_status = lv_user_status
        IMPORTING
          stonr       = lv_stonr
          return      = ls_return
      ).

    IF sy-subrc EQ 0.
      reported-userstatus = VALUE #( BASE reported-userstatus ( %key-servicedocument = ls_service_doc-servicedocument
                                                                %msg = new_message_with_text(
                                                                 severity = if_abap_behv_message=>severity-success
                                                                     text = 'Status updated successfully'
                                                                       ) ) ).
    ENDIF.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
