*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZRTR_HOCA_PARTCC................................*
DATA:  BEGIN OF STATUS_ZRTR_HOCA_PARTCC              .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZRTR_HOCA_PARTCC              .
CONTROLS: TCTRL_ZRTR_HOCA_PARTCC
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZRTR_HOCA_PARTCC              .
TABLES: ZRTR_HOCA_PARTCC               .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
