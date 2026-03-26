*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZOTCSHIPSTATUS..................................*
DATA:  BEGIN OF STATUS_ZOTCSHIPSTATUS                .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZOTCSHIPSTATUS                .
CONTROLS: TCTRL_ZOTCSHIPSTATUS
            TYPE TABLEVIEW USING SCREEN '9001'.
*.........table declarations:.................................*
TABLES: *ZOTCSHIPSTATUS                .
TABLES: ZOTCSHIPSTATUS                 .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
