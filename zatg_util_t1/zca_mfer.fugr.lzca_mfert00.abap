*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZCA_MFER........................................*
DATA:  BEGIN OF STATUS_ZCA_MFER                      .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZCA_MFER                      .
CONTROLS: TCTRL_ZCA_MFER
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZCA_MFER                      .
TABLES: ZCA_MFER                       .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
