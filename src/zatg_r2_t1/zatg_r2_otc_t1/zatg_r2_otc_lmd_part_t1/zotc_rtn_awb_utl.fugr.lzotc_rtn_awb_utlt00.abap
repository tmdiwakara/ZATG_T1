*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZOTC_RTN_AWB_UTL................................*
DATA:  BEGIN OF STATUS_ZOTC_RTN_AWB_UTL              .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZOTC_RTN_AWB_UTL              .
CONTROLS: TCTRL_ZOTC_RTN_AWB_UTL
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZOTC_RTN_AWB_UTL              .
TABLES: ZOTC_RTN_AWB_UTL               .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
