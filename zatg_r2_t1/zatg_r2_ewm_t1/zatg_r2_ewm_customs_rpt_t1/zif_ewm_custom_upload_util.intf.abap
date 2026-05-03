INTERFACE zif_ewm_custom_upload_util
  PUBLIC.

  METHODS upload_excel_data CHANGING cs_excel_content TYPE z_i_ewm_upload_excel.

  METHODS upload_create IMPORTING is_excel_content TYPE z_i_ewm_upload_excel
                        EXPORTING ev_excel_status TYPE xstring.

  METHODS download_template RETURNING VALUE(rv_template) TYPE xstring.
ENDINTERFACE.
