class ZCL_RTL_CAR_SOURCE_PARTY definition
  public
  final
  create public .

public section.

  methods GET_CAR_DETAILS .
protected section.
private section.
ENDCLASS.



CLASS ZCL_RTL_CAR_SOURCE_PARTY IMPLEMENTATION.


  METHOD get_car_details.

    DATA lt_data TYPE zotc_source_prty_t.

    DATA: ""lt_insert_data TYPE TABLE FOR CREATE zotc_source_prty_t,
      ""ls_insert_data TYPE STRUCTURE FOR CREATE zotc_source_prty_t,
*      lt_insert TYPE zotc_source_prty_t,
*      ls_insert TYPE zotc_source_prty_s,
      lt_insert TYPE TABLE OF zotc_source_prty,
      ls_insert TYPE zotc_source_prty.

    CALL FUNCTION 'ZFM_GET_CAR_MARKDOWN_DETAIL'
      DESTINATION 'DCA_CLNT_300'
*      EXPORTING
*        iv_diag_id = 'ZATA'
*        iv_sender = 'DS4CLNT300'
      IMPORTING
        et_items = lt_data.

    IF lt_data IS NOT INITIAL.

      " Prepare data for insert
      LOOP AT lt_data INTO DATA(ls_data).
        CLEAR ls_insert.

        " Map the data fields
        ls_insert-webcod = ls_data-webcod.
        ls_insert-region = ls_data-region.
        ls_insert-source = ls_data-source.
        ls_insert-soutyp = ls_data-soutyp.
        ls_insert-prioty = ls_data-prioty.
        ls_insert-conwks = ls_data-conwks.

        ls_insert-createdby = ls_data-createdby.
        ls_insert-createddate = ls_data-createddate.
        ls_insert-lastchangedby = ls_data-lastchangedby.
        ls_insert-lastchangedat = ls_data-lastchangedat.
        ls_insert-locallastchangedat = ls_data-locallastchangedat.

        APPEND ls_insert TO lt_insert.
      ENDLOOP.

      " Insert single record
      INSERT zotc_source_prty FROM TABLE @lt_insert.
      IF sy-subrc <> 0.
        ROLLBACK WORK.
        RAISE EXCEPTION TYPE cx_sy_sql_error
          EXPORTING
            sqlcode = sy-subrc.
      ELSE.
        COMMIT WORK.
      ENDIF.

*      IF sy-subrc = 0.
*        COMMIT WORK.
**        MESSAGE 'Record inserted successfully' TYPE 'S'.
*      ELSE.
*        ROLLBACK WORK.
**        MESSAGE 'Error inserting record' TYPE 'E'.
*      ENDIF.
*
*      " Perform EML INSERT operation
*      MODIFY ENTITIES OF zotc_source_prty
*      ENTITY source_priority
*      CREATE FIELDS ( webcod
*                      region
*                      source
*                      soutyp
*                      prioty
*                      conwks
*                      createdby
*                      createddate
*                      lastchangedby
*                      lastchangedat
*                      locallastchangedat )
*      WITH lt_insert_data
*      MAPPED DATA(ls_mapped)
*      FAILED DATA(ls_failed)
*      REPORTED DATA(ls_reported).
*
*      " Handle results
*      IF ls_failed IS NOT INITIAL.
*        " Handle failed operations
*        LOOP AT ls_failed-source_priority INTO DATA(ls_failed_entry).
*          " Log or handle the error
*          MESSAGE e001(z_custom) WITH 'INSERT failed FOR entry' ls_failed_entry-%cid.
*        ENDLOOP.
*      ENDIF.
*
*      IF ls_reported IS NOT INITIAL.
*        " Handle reported messages
*        LOOP AT ls_reported-source_priority INTO DATA(ls_reported_entry).
*          " Process reported messages
*          MESSAGE ls_reported_entry-%msg TYPE 'I'.
*        ENDLOOP.
*      ENDIF.
*
*      " Commit the transaction
*      COMMIT ENTITIES.
*
    ENDIF.

  ENDMETHOD.
ENDCLASS.
