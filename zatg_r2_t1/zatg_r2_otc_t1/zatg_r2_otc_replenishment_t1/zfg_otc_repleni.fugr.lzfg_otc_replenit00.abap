*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZMDM_SRCELST_PAR................................*
DATA:  BEGIN OF STATUS_ZMDM_SRCELST_PAR              .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZMDM_SRCELST_PAR              .
CONTROLS: TCTRL_ZMDM_SRCELST_PAR
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZMDM_SRCELST_PAR              .
TABLES: ZMDM_SRCELST_PAR               .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
