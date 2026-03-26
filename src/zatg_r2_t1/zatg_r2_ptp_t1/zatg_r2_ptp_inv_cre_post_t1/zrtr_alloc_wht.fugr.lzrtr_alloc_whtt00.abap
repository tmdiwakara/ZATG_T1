*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZRTR_ALLOC_WHT..................................*
DATA:  BEGIN OF STATUS_ZRTR_ALLOC_WHT                .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZRTR_ALLOC_WHT                .
CONTROLS: TCTRL_ZRTR_ALLOC_WHT
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZRTR_ALLOC_WHT                .
TABLES: ZRTR_ALLOC_WHT                 .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
