@EndUserText.label: 'Contract Template Download Parameters'
define abstract entity Z_A_PTP_CONDCON_DNLD_PARAM
{
  @EndUserText.label: 'Vendor'
  vendor               : lifnr;
  
  @EndUserText.label: 'Purchase Organization'
  purchasing_org       : ekorg;
  
  @EndUserText.label: 'Purchase Group'
  purchasing_group     : ekgrp;
}
