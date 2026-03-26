*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZCA_PARAMETER...................................*
DATA:  BEGIN OF STATUS_ZCA_PARAMETER                 .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZCA_PARAMETER                 .
CONTROLS: TCTRL_ZCA_PARAMETER
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZCA_PARAMETER                 .
TABLES: ZCA_PARAMETER                  .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
