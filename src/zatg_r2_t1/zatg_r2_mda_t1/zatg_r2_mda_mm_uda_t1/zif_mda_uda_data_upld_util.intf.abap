INTERFACE zif_mda_uda_data_upld_util
  PUBLIC.

  TYPES: BEGIN OF gty_uda_id_download,
           udaid              TYPE n LENGTH 6,
           udaid_text         TYPE c LENGTH 60,
           uda_valueid        TYPE n LENGTH 6,
           uda_valueid_text   TYPE c LENGTH 60,
           uda_type           TYPE c LENGTH 10,
           uda_classification TYPE c LENGTH 10,
           userid             TYPE syuname,
           change_date        TYPE timestampl,
         END OF gty_uda_id_download.

  TYPES: BEGIN OF gty_uda_id_upload,
           udaid            TYPE n LENGTH 6,
           udaid_text       TYPE c LENGTH 60,
           uda_valueid      TYPE n LENGTH 6,
           uda_valueid_text TYPE c LENGTH 60,
           uda_type         TYPE c LENGTH 10,
         END OF gty_uda_id_upload.

  TYPES: BEGIN OF gty_uda_assignment_download,
           material     TYPE matnr,
           material_var TYPE matnr,
           sales_org    TYPE vkorg,
           dist_channel TYPE vtweg,
           plant        TYPE werks_d,
           uda_id       TYPE n LENGTH 6,
           uda_value_id TYPE n LENGTH 6,
           uda_id_text  TYPE c LENGTH 60,
           uda_class    TYPE c LENGTH 10,
           uda_type     TYPE c LENGTH 10,
           userid       TYPE syuname,
           change_date  TYPE timestampl,
         END OF gty_uda_assignment_download.

  TYPES: BEGIN OF gty_uda_assignment_upload,
           material     TYPE matnr,
           material_var TYPE matnr,
           sales_org    TYPE vkorg,
           dist_channel TYPE vtweg,
           plant        TYPE werks_d,
           uda_id       TYPE n LENGTH 6,
           uda_value_id TYPE n LENGTH 6,
           uda_id_text  TYPE c LENGTH 60,
         END OF gty_uda_assignment_upload.

  TYPES: BEGIN OF gty_uda_assignment_delete,
           material     TYPE matnr,
           material_var TYPE matnr,
           plant        TYPE werks_d,
           uda_id       TYPE n LENGTH 6,
           uda_value_id TYPE n LENGTH 6,
           uda_id_text  TYPE c LENGTH 60,
         END OF gty_uda_assignment_delete.

  TYPES gt_uda_id_download       TYPE TABLE OF gty_uda_id_download WITH DEFAULT KEY.
  TYPES gt_uda_assign_download   TYPE TABLE OF gty_uda_assignment_download WITH DEFAULT KEY.
  TYPES gt_uda_id_upload         TYPE TABLE OF gty_uda_id_upload WITH DEFAULT KEY.
  TYPES gt_uda_assignment_upload TYPE TABLE OF gty_uda_assignment_upload WITH DEFAULT KEY.
  TYPES gt_uda_assignment_delete TYPE TABLE OF gty_uda_assignment_delete WITH DEFAULT KEY.
  TYPES gty_classification       TYPE c LENGTH 10.

  METHODS get_uda_id_details IMPORTING ir_uda_id         TYPE if_rap_query_filter=>tt_range_option
                                       iv_classification TYPE gty_classification
                                       iv_orderby        TYPE string OPTIONAL
                             RETURNING VALUE(rt_uda_ids) TYPE gt_uda_id_download.

  METHODS get_uda_assignment IMPORTING ir_uda_id                TYPE if_rap_query_filter=>tt_range_option
                                       ir_material              TYPE if_rap_query_filter=>tt_range_option
                                       iv_classification        TYPE gty_classification
                                       iv_orderby               TYPE string OPTIONAL
                             RETURNING VALUE(rt_uda_assignment) TYPE gt_uda_assign_download.

  METHODS create_uda IMPORTING ls_upload_details       TYPE z_i_mda_uda_data_upload
                     EXPORTING ev_log_base64           TYPE xstring
                               ev_uda_table_upd_status TYPE string
                               ev_no_data_exist        TYPE string.

  METHODS delete_uda IMPORTING ls_upload_details       TYPE z_i_mda_uda_data_upload
                     EXPORTING ev_log_base64           TYPE xstring
                               ev_uda_table_upd_status TYPE string
                               ev_no_data_exist        TYPE string.
ENDINTERFACE.
