*---------------------------------------------------------------------*
*    program for:   TABLEFRAME_ZOTC_BC_VALIDCRI
*---------------------------------------------------------------------*
FUNCTION TABLEFRAME_ZOTC_BC_VALIDCRI   .

  PERFORM TABLEFRAME TABLES X_HEADER X_NAMTAB DBA_SELLIST DPL_SELLIST
                            EXCL_CUA_FUNCT
                     USING  CORR_NUMBER VIEW_ACTION VIEW_NAME.

ENDFUNCTION.
