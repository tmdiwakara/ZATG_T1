@EndUserText.label: 'Return Order Error File info'
define abstract entity z_i_otc_ret_errorlog
{
  vbeln           : vbeln;
  file_id         : zfileid;
  status          : bapi_mtype;
  remarks         : bapi_msg;
  exemode         : char1;
  file_name       : char256;
  created_by      : syuname;
  created_at      : timestampl;
  last_changed_by : syuname;
  last_changed_at : timestampl;

}
