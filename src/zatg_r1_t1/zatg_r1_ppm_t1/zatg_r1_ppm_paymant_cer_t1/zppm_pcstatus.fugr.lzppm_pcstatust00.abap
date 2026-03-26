*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZPPM_PCSTATUS...................................*
DATA:  BEGIN OF STATUS_ZPPM_PCSTATUS                 .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZPPM_PCSTATUS                 .
CONTROLS: TCTRL_ZPPM_PCSTATUS
            TYPE TABLEVIEW USING SCREEN '0001'.
*...processing: ZPPM_PCTYPE.....................................*
DATA:  BEGIN OF STATUS_ZPPM_PCTYPE                   .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZPPM_PCTYPE                   .
CONTROLS: TCTRL_ZPPM_PCTYPE
            TYPE TABLEVIEW USING SCREEN '0002'.
*.........table declarations:.................................*
TABLES: *ZPPM_PCSTATUS                 .
TABLES: *ZPPM_PCTYPE                   .
TABLES: ZPPM_PCSTATUS                  .
TABLES: ZPPM_PCTYPE                    .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
