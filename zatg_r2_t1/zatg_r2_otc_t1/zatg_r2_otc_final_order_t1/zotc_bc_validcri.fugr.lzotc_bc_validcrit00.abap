*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZOTC_BC_VALIDCRI................................*
DATA:  BEGIN OF STATUS_ZOTC_BC_VALIDCRI              .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZOTC_BC_VALIDCRI              .
CONTROLS: TCTRL_ZOTC_BC_VALIDCRI
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZOTC_BC_VALIDCRI              .
TABLES: ZOTC_BC_VALIDCRI               .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
