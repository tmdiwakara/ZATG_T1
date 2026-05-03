CLASS zcl_ptp_singlton_mail_rspnse DEFINITION
  PUBLIC
  FINAL
  CREATE PRIVATE.

  PUBLIC SECTION.
    TYPES: BEGIN OF ty_mail_response,
             purchaseord TYPE ebeln,
             orditm      TYPE ebelp,
             material    TYPE matnr,
             message     TYPE string,
             createdby   TYPE string,
             createdon   TYPE timestampl,
           END OF ty_mail_response.

    TYPES: tt_mail_response TYPE TABLE OF z_a_ptp_response.

    CLASS-METHODS:
      get_instance
        RETURNING VALUE(ro_instance) TYPE REF TO zcl_ptp_singlton_mail_rspnse,

      send_mail_response
        IMPORTING
          it_mail_data TYPE tt_mail_response,

      get_mail_response
        EXPORTING
          et_mail_data TYPE tt_mail_response.

  PRIVATE SECTION.
    CLASS-DATA: go_instance  TYPE REF TO zcl_ptp_singlton_mail_rspnse,
                gt_mail_data TYPE tt_mail_response.

ENDCLASS.



CLASS zcl_ptp_singlton_mail_rspnse IMPLEMENTATION.

  METHOD get_instance.
    " Singleton pattern implementation
    IF go_instance IS NOT BOUND.
      CREATE OBJECT go_instance.
    ENDIF.
    ro_instance = go_instance.
  ENDMETHOD.

  METHOD send_mail_response.
    " Set the mail response data
    gt_mail_data = it_mail_data.
  ENDMETHOD.

  METHOD get_mail_response.
    " Get the mail response data
    et_mail_data = gt_mail_data.
  ENDMETHOD.

ENDCLASS.
