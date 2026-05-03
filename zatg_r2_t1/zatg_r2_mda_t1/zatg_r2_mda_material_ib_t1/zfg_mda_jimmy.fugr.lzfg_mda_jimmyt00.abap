*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZTMDA_JIMMY_CHOO................................*
DATA:  BEGIN OF STATUS_ZTMDA_JIMMY_CHOO              .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZTMDA_JIMMY_CHOO              .
CONTROLS: TCTRL_ZTMDA_JIMMY_CHOO
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZTMDA_JIMMY_CHOO              .
TABLES: ZTMDA_JIMMY_CHOO               .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
