*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZPPM_VRSTATUS...................................*
DATA:  BEGIN OF STATUS_ZPPM_VRSTATUS                 .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZPPM_VRSTATUS                 .
CONTROLS: TCTRL_ZPPM_VRSTATUS
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZPPM_VRSTATUS                 .
TABLES: ZPPM_VRSTATUS                  .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
