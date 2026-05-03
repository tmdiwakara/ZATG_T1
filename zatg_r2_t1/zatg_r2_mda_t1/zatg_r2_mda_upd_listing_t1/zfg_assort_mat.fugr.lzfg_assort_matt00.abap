*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZTMDA_ASSORT_MAT................................*
DATA:  BEGIN OF STATUS_ZTMDA_ASSORT_MAT              .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZTMDA_ASSORT_MAT              .
CONTROLS: TCTRL_ZTMDA_ASSORT_MAT
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZTMDA_ASSORT_MAT              .
TABLES: ZTMDA_ASSORT_MAT               .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
