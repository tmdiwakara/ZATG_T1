*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZRTR_ALLOC_POST.................................*
DATA:  BEGIN OF STATUS_ZRTR_ALLOC_POST               .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZRTR_ALLOC_POST               .
CONTROLS: TCTRL_ZRTR_ALLOC_POST
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZRTR_ALLOC_POST               .
TABLES: ZRTR_ALLOC_POST                .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
