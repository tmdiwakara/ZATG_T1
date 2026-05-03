*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZRTR_AL_INV_HEAD................................*
DATA:  BEGIN OF STATUS_ZRTR_AL_INV_HEAD              .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZRTR_AL_INV_HEAD              .
CONTROLS: TCTRL_ZRTR_AL_INV_HEAD
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZRTR_AL_INV_HEAD              .
TABLES: ZRTR_AL_INV_HEAD               .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
