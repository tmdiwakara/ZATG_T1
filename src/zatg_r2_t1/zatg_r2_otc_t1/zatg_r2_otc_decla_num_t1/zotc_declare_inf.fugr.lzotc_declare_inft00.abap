*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZOTC_DECLARE_INF................................*
DATA:  BEGIN OF STATUS_ZOTC_DECLARE_INF              .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZOTC_DECLARE_INF              .
CONTROLS: TCTRL_ZOTC_DECLARE_INF
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZOTC_DECLARE_INF              .
TABLES: ZOTC_DECLARE_INF               .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
