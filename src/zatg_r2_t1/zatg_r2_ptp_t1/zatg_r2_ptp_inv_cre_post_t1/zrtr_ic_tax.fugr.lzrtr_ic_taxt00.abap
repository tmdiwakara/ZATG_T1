*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZRTR_IC_TAX.....................................*
DATA:  BEGIN OF STATUS_ZRTR_IC_TAX                   .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZRTR_IC_TAX                   .
CONTROLS: TCTRL_ZRTR_IC_TAX
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZRTR_IC_TAX                   .
TABLES: ZRTR_IC_TAX                    .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
