@EndUserText.label: 'PO Upload - Validation Result'
define root abstract entity Z_A_PTP_PO_VLDTN_RSLT
{
  key field_id : sysuuid_x16;
      job_id   : sysuuid_x16;
      
      _exlRow  : composition [ 1..*] of Z_A_PTP_PO_RESULT ;
}
