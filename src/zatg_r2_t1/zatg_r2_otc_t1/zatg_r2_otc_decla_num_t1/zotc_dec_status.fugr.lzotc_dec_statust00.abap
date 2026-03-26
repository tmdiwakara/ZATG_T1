*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZOTC_DEC_STATUS.................................*
DATA:  BEGIN OF STATUS_ZOTC_DEC_STATUS               .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZOTC_DEC_STATUS               .
CONTROLS: TCTRL_ZOTC_DEC_STATUS
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZOTC_DEC_STATUS               .
TABLES: ZOTC_DEC_STATUS                .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
