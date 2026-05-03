*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZOTC_DUBAI_CUSCO................................*
DATA:  BEGIN OF STATUS_ZOTC_DUBAI_CUSCO              .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZOTC_DUBAI_CUSCO              .
CONTROLS: TCTRL_ZOTC_DUBAI_CUSCO
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZOTC_DUBAI_CUSCO              .
TABLES: ZOTC_DUBAI_CUSCO               .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
