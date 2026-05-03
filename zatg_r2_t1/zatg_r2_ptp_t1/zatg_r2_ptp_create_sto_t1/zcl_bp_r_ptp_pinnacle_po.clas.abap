CLASS zcl_bp_r_ptp_pinnacle_po DEFINITION PUBLIC ABSTRACT FINAL FOR BEHAVIOR OF z_r_ptp_pinnaclepurchorder.
PUBLIC SECTION.
  TYPES: BEGIN OF gty_email_queue,
           sender TYPE cl_bcs_mail_message=>ty_address,
           recipient TYPE cl_bcs_mail_message=>ty_address,
           subject TYPE cl_bcs_mail_message=>ty_subject,
           csv_content TYPE string,
           attachment_name TYPE string,
         END OF gty_email_queue.

    CLASS-DATA: gt_email_queue TYPE TABLE OF gty_email_queue.

ENDCLASS.

CLASS zcl_bp_r_ptp_pinnacle_po IMPLEMENTATION.
ENDCLASS.
