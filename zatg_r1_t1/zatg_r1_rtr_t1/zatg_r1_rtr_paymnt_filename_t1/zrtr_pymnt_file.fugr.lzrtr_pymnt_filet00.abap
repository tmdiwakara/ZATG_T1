*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZRTR_PYMNT_FILE.................................*
DATA:  BEGIN OF STATUS_ZRTR_PYMNT_FILE               .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZRTR_PYMNT_FILE               .
CONTROLS: TCTRL_ZRTR_PYMNT_FILE
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZRTR_PYMNT_FILE               .
TABLES: ZRTR_PYMNT_FILE                .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
