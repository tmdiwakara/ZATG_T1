*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZTMDA_MAT_BRAND.................................*
DATA:  BEGIN OF STATUS_ZTMDA_MAT_BRAND               .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZTMDA_MAT_BRAND               .
CONTROLS: TCTRL_ZTMDA_MAT_BRAND
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZTMDA_MAT_BRAND               .
TABLES: ZTMDA_MAT_BRAND                .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
