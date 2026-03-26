@EndUserText.label: 'Abstract Entity for Pass File Info'
define abstract entity Z_A_CA_FILE_INFO
{
  file_id            : zfileid;
  ricef_id           : zca_param_ricefid;
  entity             : zchar20;
  TransportRequestID : trkorr;
}
