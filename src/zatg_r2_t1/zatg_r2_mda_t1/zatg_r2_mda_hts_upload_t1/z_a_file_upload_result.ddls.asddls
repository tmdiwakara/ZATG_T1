@EndUserText.label: 'File Upload Result'
define abstract entity Z_A_FILE_UPLOAD_RESULT
{
  hashkey : abap.char(32);
  recordId          : abap.char(10);
  status            : abap.char(1);
  message           : abap.char(255);
  l1_hierarchy      : abap.char(18);
  l2_hierarchy      : abap.char(18);
  l3_hierarchy      : abap.char(18);
  l4_hierarchy      : abap.char(18);
  l5_hierarchy      : abap.char(18);
  l6_hierarchy      : abap.char(18);
  l7_hierarchy      : abap.char(18);
  l8_hierarchy      : abap.char(18);
  l9_hierarchy      : abap.char(18);
  AE                : abap.char(30);
  SA                : abap.char(30);
  KW                : abap.char(30);
  QA                : abap.char(30);
  BH                : abap.char(30);
  OM                : abap.char(30);
  Text : abap.char( 1024 );
}
