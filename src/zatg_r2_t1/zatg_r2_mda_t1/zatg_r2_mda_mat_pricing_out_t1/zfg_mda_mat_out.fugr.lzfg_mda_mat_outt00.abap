*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZTMDA_FIELD_RELV................................*
DATA:  BEGIN OF STATUS_ZTMDA_FIELD_RELV              .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZTMDA_FIELD_RELV              .
CONTROLS: TCTRL_ZTMDA_FIELD_RELV
            TYPE TABLEVIEW USING SCREEN '0002'.
*...processing: ZTMDA_FIELD_REV.................................*
DATA:  BEGIN OF STATUS_ZTMDA_FIELD_REV               .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZTMDA_FIELD_REV               .
CONTROLS: TCTRL_ZTMDA_FIELD_REV
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZTMDA_FIELD_RELV              .
TABLES: *ZTMDA_FIELD_REV               .
TABLES: ZTMDA_FIELD_RELV               .
TABLES: ZTMDA_FIELD_REV                .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
