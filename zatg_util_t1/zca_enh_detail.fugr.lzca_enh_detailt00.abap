*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZCA_ENH_DETAIL..................................*
DATA:  BEGIN OF STATUS_ZCA_ENH_DETAIL                .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZCA_ENH_DETAIL                .
CONTROLS: TCTRL_ZCA_ENH_DETAIL
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZCA_ENH_DETAIL                .
TABLES: ZCA_ENH_DETAIL                 .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
