*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZPROD_PRIORTY...................................*
DATA:  BEGIN OF STATUS_ZPROD_PRIORTY                 .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZPROD_PRIORTY                 .
CONTROLS: TCTRL_ZPROD_PRIORTY
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZPROD_PRIORTY                 .
TABLES: ZPROD_PRIORTY                  .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
