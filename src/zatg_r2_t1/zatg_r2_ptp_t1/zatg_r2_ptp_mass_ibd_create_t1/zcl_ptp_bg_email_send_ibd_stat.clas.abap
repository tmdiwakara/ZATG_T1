CLASS zcl_ptp_bg_email_send_ibd_stat DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    TYPES: gtt_data TYPE TABLE OF z_a_ptp_response.

    METHODS constructor
      IMPORTING it_data     TYPE gtt_data
                iv_receiver TYPE sy-uname.

    METHODS: send_email.

  PROTECTED SECTION.
  PRIVATE SECTION.
    DATA: gt_edids    TYPE STANDARD TABLE OF z_a_ptp_response,
          gv_receiver TYPE sy-uname.

ENDCLASS.



CLASS zcl_ptp_bg_email_send_ibd_stat IMPLEMENTATION.

  METHOD send_email.

    DATA: lv_sender_email TYPE  cl_bcs_mail_message=>ty_address,
          lv_subj  type cl_bcs_mail_message=>ty_subject.

    DATA: lv_recipient_id TYPE cl_bcs_mail_message=>ty_address.

    " getting the sap user mail id
    SELECT SINGLE FROM z_i_sapuser_email FIELDS email
    WHERE userid = @gv_receiver
    INTO @lv_recipient_id.
    IF sy-subrc IS INITIAL.

      DATA: lt_csv_lines TYPE string_table.
      " CSV Header
      APPEND |Status, Purchase Order,Order Item,Material,Message,Filename,Created by,Created On| TO lt_csv_lines.
      APPEND LINES OF VALUE string_table(
         FOR ls_data IN gt_edids
              ( |{ ls_data-status },{ ls_data-purchaseorder },{ ls_data-orditm },{ ls_data-material },{ ls_data-message },{ ls_data-filename },{ ls_data-createdby },{ ls_data-createdon+0(8) }| )
                ) TO lt_csv_lines.

      DATA(lv_filename) = VALUE string( gt_edids[ 1 ]-filename ).

      " Create final CSV content with BOM for Excel
      DATA(lv_csv_content) = |{ cl_abap_char_utilities=>byte_order_mark_utf8 }{ concat_lines_of( table = lt_csv_lines sep = cl_abap_char_utilities=>cr_lf ) }|.
      lv_csv_content = lv_csv_content+6.
      "fetching the sender mail ID from the parameter table
      SELECT SINGLE FROM z_i_ca_parameter
        FIELDS propertyval1
        WHERE ricefid    = @zcl_atg_ptp_constants=>gc_ptp_e0001_ricef
          AND actioncode = @zcl_atg_ptp_constants=>gc_ptp_e0001_action
          AND propname1  = @zcl_atg_ptp_constants=>gc_ptp_e0001_property
          INTO @DATA(lv_value).
      IF  lv_value IS NOT INITIAL.
        lv_sender_email = lv_value.
      ENDIF.
      TRY.
          DATA(lo_mail) = cl_bcs_mail_message=>create_instance( ).

          lo_mail->set_sender( lv_sender_email ).
          lo_mail->add_recipient( lv_recipient_id ).

          lv_subj = |Mass Upload Inbound Delivery report { lv_filename } |.
          DATA(lv_attachment_name) = VALUE string( ).
          split lv_filename AT '.' INTO lv_attachment_name DATA(lv_ext).
          lv_attachment_name = |{ lv_attachment_name }_Status.csv|.

          lo_mail->set_subject( lv_subj ).
          lo_mail->set_main( cl_bcs_mail_textpart=>create_instance(
              iv_content      = '<h1>List of status</h1><p>See the attachment for complete status report for the Inbound delivery creation.</p>'
              iv_content_type = 'text/html' ) ).

          lo_mail->add_attachment( cl_bcs_mail_textpart=>create_instance( iv_content      = lv_csv_content
                                                                          iv_content_type = 'text/plain'
                                                                          iv_filename     = lv_attachment_name ) ).

          lo_mail->send_async( ).
      ENDTRY.
    ENDIF.
  ENDMETHOD.

  METHOD constructor.
    gt_edids = it_data[].
    gv_receiver = iv_receiver.
  ENDMETHOD.

ENDCLASS.
