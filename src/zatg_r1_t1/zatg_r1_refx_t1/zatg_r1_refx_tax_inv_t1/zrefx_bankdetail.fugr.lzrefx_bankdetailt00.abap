*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZREFX_BANKDETAIL................................*
DATA:  BEGIN OF STATUS_ZREFX_BANKDETAIL              .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZREFX_BANKDETAIL              .
CONTROLS: TCTRL_ZREFX_BANKDETAIL
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZREFX_BANKDETAIL              .
TABLES: ZREFX_BANKDETAIL               .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
