*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZOTC_DCBC_CODE..................................*
DATA:  BEGIN OF STATUS_ZOTC_DCBC_CODE                .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZOTC_DCBC_CODE                .
CONTROLS: TCTRL_ZOTC_DCBC_CODE
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZOTC_DCBC_CODE                .
TABLES: ZOTC_DCBC_CODE                 .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
