*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZOTCDISPPARAM...................................*
DATA:  BEGIN OF STATUS_ZOTCDISPPARAM                 .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZOTCDISPPARAM                 .
CONTROLS: TCTRL_ZOTCDISPPARAM
            TYPE TABLEVIEW USING SCREEN '0002'.
*.........table declarations:.................................*
TABLES: *ZOTCDISPPARAM                 .
TABLES: ZOTCDISPPARAM                  .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
