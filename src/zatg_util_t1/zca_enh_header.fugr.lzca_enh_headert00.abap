*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZCA_ENH_HEADER..................................*
DATA:  BEGIN OF STATUS_ZCA_ENH_HEADER                .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZCA_ENH_HEADER                .
CONTROLS: TCTRL_ZCA_ENH_HEADER
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZCA_ENH_HEADER                .
TABLES: ZCA_ENH_HEADER                 .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
