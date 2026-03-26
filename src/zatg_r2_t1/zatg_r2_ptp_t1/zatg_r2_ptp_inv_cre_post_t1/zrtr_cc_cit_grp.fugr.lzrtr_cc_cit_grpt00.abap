*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZRTR_CC_CIT_GRP.................................*
DATA:  BEGIN OF STATUS_ZRTR_CC_CIT_GRP               .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZRTR_CC_CIT_GRP               .
CONTROLS: TCTRL_ZRTR_CC_CIT_GRP
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZRTR_CC_CIT_GRP               .
TABLES: ZRTR_CC_CIT_GRP                .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
