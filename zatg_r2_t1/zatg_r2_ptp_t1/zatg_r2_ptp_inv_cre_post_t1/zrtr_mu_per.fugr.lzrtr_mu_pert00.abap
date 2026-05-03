*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZRTR_MU_PER.....................................*
DATA:  BEGIN OF STATUS_ZRTR_MU_PER                   .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZRTR_MU_PER                   .
CONTROLS: TCTRL_ZRTR_MU_PER
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZRTR_MU_PER                   .
TABLES: ZRTR_MU_PER                    .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
