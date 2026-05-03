*---------------------------------------------------------------------*
*    program for:   TABLEFRAME_ZTMDA_MAT_BRAND
*---------------------------------------------------------------------*
FUNCTION TABLEFRAME_ZTMDA_MAT_BRAND    .

  PERFORM TABLEFRAME TABLES X_HEADER X_NAMTAB DBA_SELLIST DPL_SELLIST
                            EXCL_CUA_FUNCT
                     USING  CORR_NUMBER VIEW_ACTION VIEW_NAME.

ENDFUNCTION.
