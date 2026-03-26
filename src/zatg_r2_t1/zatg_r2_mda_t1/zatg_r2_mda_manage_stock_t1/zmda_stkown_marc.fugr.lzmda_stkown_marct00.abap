*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZMDA_STKOWN_MARC................................*
DATA:  BEGIN OF STATUS_ZMDA_STKOWN_MARC              .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZMDA_STKOWN_MARC              .
CONTROLS: TCTRL_ZMDA_STKOWN_MARC
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZMDA_STKOWN_MARC              .
TABLES: ZMDA_STKOWN_MARC               .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
