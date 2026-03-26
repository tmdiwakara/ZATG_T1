*----------------------------------------------------------------------*
***INCLUDE LZRTR_AL_INV_POSTF01.
*----------------------------------------------------------------------*
*----------------------------------------------------------------------*
***INCLUDE LZRTR_HOCA_PARTCCF01.
*----------------------------------------------------------------------*
FORM create_entry.

  DATA : lv_created_timestamp TYPE timestampl.
  GET TIME STAMP FIELD lv_created_timestamp.

  zrtr_al_inv_post-createdby = sy-uname.
  zrtr_al_inv_post-createdon = lv_created_timestamp.

ENDFORM.

FORM change_entry.

  DATA: lv_tabix     TYPE sy-tabix,
        lv_timestamp TYPE timestampl.

  DATA(lv_subrc) = sy-subrc.

  LOOP AT total.
    IF <action> = aendern.
      READ TABLE extract WITH KEY <vim_xtotal_key>.
      IF sy-subrc = 0.
        lv_tabix = sy-tabix.
      ELSE.
        CLEAR lv_tabix.
      ENDIF.
      ASSIGN COMPONENT 'LAST_CHANGED_AT' OF STRUCTURE <vim_total_struc> TO FIELD-SYMBOL(<lf_changed_at>).
      IF sy-subrc = 0.
        GET TIME STAMP FIELD lv_timestamp.
        <lf_changed_at> = lv_timestamp.
      ENDIF.
      ASSIGN COMPONENT 'LAST_CHANGED_BY' OF STRUCTURE <vim_total_struc> TO FIELD-SYMBOL(<lf_changed_by>).
      IF sy-subrc = 0.
        <lf_changed_by> = sy-uname.
      ENDIF.
      MODIFY total.
      IF lv_tabix > 0.
        extract = total.
        MODIFY extract INDEX lv_tabix.
      ENDIF.
    ENDIF.
  ENDLOOP.

  sy-subrc = lv_subrc.

ENDFORM.
