*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZRTR_AL_INV_POST................................*
DATA:  BEGIN OF STATUS_ZRTR_AL_INV_POST              .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZRTR_AL_INV_POST              .
CONTROLS: TCTRL_ZRTR_AL_INV_POST
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZRTR_AL_INV_POST              .
TABLES: ZRTR_AL_INV_POST               .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
