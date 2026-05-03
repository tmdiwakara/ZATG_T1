*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZRPM_DEC_STAT...................................*
DATA:  BEGIN OF STATUS_ZRPM_DEC_STAT                 .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZRPM_DEC_STAT                 .
CONTROLS: TCTRL_ZRPM_DEC_STAT
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZRPM_DEC_STAT                 .
TABLES: ZRPM_DEC_STAT                  .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
