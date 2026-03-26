*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZOTC_CARI_BPCODE................................*
DATA:  BEGIN OF STATUS_ZOTC_CARI_BPCODE              .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZOTC_CARI_BPCODE              .
CONTROLS: TCTRL_ZOTC_CARI_BPCODE
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZOTC_CARI_BPCODE              .
TABLES: ZOTC_CARI_BPCODE               .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
