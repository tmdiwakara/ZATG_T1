@EndUserText.label: 'Excel File Upload'
define abstract entity Z_A_FILE_UPLOAD
{
  FileId  : zfileid;
  RicefId : zca_param_ricefid;
  data : abap.string( 1024 );
}
