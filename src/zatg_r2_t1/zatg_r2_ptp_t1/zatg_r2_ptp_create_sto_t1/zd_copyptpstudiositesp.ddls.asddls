@EndUserText.label: 'Copy PTP Studio Sites'
define abstract entity ZD_CopyPtpStudioSitesP
{
  @EndUserText.label: 'New Company Code'
  CompanyCode : BUKRS;
  @EndUserText.label: 'New Purchasing Org.'
  PurchOrg : EKORG;
  @EndUserText.label: 'New Store ID'
  StoreLocId : ZPTPSTOREID;
  @EndUserText.label: 'New Site'
  StudioLocId : ZPTPLOCID;
  
}
