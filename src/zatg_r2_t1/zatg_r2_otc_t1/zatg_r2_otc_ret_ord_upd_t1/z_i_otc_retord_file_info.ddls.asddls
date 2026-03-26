@EndUserText.label: 'Return Order File Info'
define abstract entity z_i_otc_retord_file_info

{
  file_id     : zfileid;
  ricef_id    : zca_param_ricefid;
  entity      : char60;
  ProcessMode : zchar1;
}
