*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZPRODREGSTATUS..................................*
DATA:  BEGIN OF STATUS_ZPRODREGSTATUS                .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZPRODREGSTATUS                .
CONTROLS: TCTRL_ZPRODREGSTATUS
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZPRODREGSTATUS                .
TABLES: ZPRODREGSTATUS                 .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
