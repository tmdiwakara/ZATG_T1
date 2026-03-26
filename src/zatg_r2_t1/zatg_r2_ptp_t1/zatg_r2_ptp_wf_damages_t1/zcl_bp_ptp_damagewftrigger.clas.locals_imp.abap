CLASS lhc_wftriger DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR wftriger RESULT result.
    METHODS mandatory_check FOR VALIDATE ON SAVE
      IMPORTING keys FOR wftriger~mandatory_check.

ENDCLASS.

CLASS lhc_wftriger IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD mandatory_check.
    READ ENTITIES OF z_r_ptp_damagewftrigger IN LOCAL MODE
  ENTITY wftriger
  FIELDS ( wfuser )
  WITH CORRESPONDING #( keys )
  RESULT DATA(lt_damagewftrigger).

    LOOP AT lt_damagewftrigger INTO DATA(lv_damagewftrigger).
      """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      "Priority
      IF lv_damagewftrigger-wfuser IS INITIAL.
        APPEND VALUE #( %tky = lv_damagewftrigger-%tky ) TO failed-wftriger.

        APPEND VALUE #( %tky = lv_damagewftrigger-%tky
                        %msg = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-error
                                 text     = TEXT-000 "'E-Mail Address is mandatory'
                                 )
                        %element-wfuser = if_abap_behv=>mk-on
                                ) TO reported-wftriger.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
