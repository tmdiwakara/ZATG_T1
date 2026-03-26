*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZOTC_MI_FUACTVT.................................*
DATA:  BEGIN OF STATUS_ZOTC_MI_FUACTVT               .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZOTC_MI_FUACTVT               .
CONTROLS: TCTRL_ZOTC_MI_FUACTVT
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZOTC_MI_FUACTVT               .
TABLES: ZOTC_MI_FUACTVT                .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
