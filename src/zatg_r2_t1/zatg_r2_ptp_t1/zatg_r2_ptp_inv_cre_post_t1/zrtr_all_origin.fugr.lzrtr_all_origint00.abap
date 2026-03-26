*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZRTR_ALL_ORIGIN.................................*
DATA:  BEGIN OF STATUS_ZRTR_ALL_ORIGIN               .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZRTR_ALL_ORIGIN               .
CONTROLS: TCTRL_ZRTR_ALL_ORIGIN
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZRTR_ALL_ORIGIN               .
TABLES: ZRTR_ALL_ORIGIN                .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
