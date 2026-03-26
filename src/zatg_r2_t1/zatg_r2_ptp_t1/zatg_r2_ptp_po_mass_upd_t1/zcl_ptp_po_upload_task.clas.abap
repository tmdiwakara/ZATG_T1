CLASS zcl_ptp_po_upload_task DEFINITION
  PUBLIC FINAL
  CREATE PUBLIC.


  PUBLIC SECTION.
    METHODS constructor
      IMPORTING
        iv_file_id TYPE SYSUUID_X16
        iv_user    TYPE syuname.
    INTERFACES if_bgmc_op_single.
    INTERFACES if_serializable_object.  " Required for bgPF


  PRIVATE SECTION.
    DATA: mv_file_id TYPE SYSUUID_X16,
          mv_user    TYPE syuname.

    METHODS:
      process_excel_file,
      update_status
        IMPORTING
          iv_row     TYPE i
          iv_status  TYPE char1
          iv_message TYPE string
          iv_po      TYPE ebeln OPTIONAL.
ENDCLASS.

CLASS zcl_ptp_po_upload_task IMPLEMENTATION.

  METHOD constructor.
    mv_file_id = iv_file_id.
    mv_user    = iv_user.
  ENDMETHOD.

  METHOD if_bgmc_op_single~execute.
    " This runs in the background
    process_excel_file( ).
  ENDMETHOD.

  METHOD process_excel_file.
    DATA: lt_excel_data TYPE STANDARD TABLE OF zptp_poupld_row,
          lv_total      TYPE i,
          lv_processed  TYPE i.

    " 1. Read file from upload service
    " 2. Parse Excel
    " 3. Process each row

    LOOP AT lt_excel_data INTO DATA(ls_row).
      lv_processed += 1.

      TRY.
          " Create material/PO for this row
          "DATA(lv_po_number) = zcl_po_creator=>create_po( ls_row ).

          " Update status - Success
          update_status(
            iv_row     = lv_processed
            iv_status  = 'S'
            iv_message = 'PO Created'
            iv_po      = ''
          ).

        CATCH cx_root INTO DATA(lx_error).
          " Update status - Error
          update_status(
            iv_row     = lv_processed
            iv_status  = 'E'
            iv_message = lx_error->get_text( )
          ).
      ENDTRY.

      " Commit after each row (or batch)
      IF lv_processed MOD 10 = 0.
        COMMIT WORK.
      ENDIF.
    ENDLOOP.

    COMMIT WORK.
  ENDMETHOD.

  METHOD update_status.
    " Update the status table for real-time tracking
*    UPDATE zpo_upload_status SET
*      status     = iv_status
*      message    = iv_message
*      po_number  = iv_po
*      updated_at = utclong_current( )
*      processed  = iv_row
*    WHERE file_id = mv_file_id
*      AND row_number = iv_row.

    COMMIT WORK.  " Commit immediately for real-time visibility
  ENDMETHOD.

ENDCLASS.
