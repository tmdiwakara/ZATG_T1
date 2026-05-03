*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZMDA_STOCKOWN...................................*
DATA:  BEGIN OF STATUS_ZMDA_STOCKOWN                 .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZMDA_STOCKOWN                 .
CONTROLS: TCTRL_ZMDA_STOCKOWN
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZMDA_STOCKOWN                 .
TABLES: ZMDA_STOCKOWN                  .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
