@EndUserText.label: 'Maintain PTP Studio Sites'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
define view entity Z_C_PTP_StudioSite
  as projection on Z_I_PTP_StudioSite
{
  key CompanyCode,
  key PurchOrg,
  key StoreLocId,
  key StudioLocId,
  CreatedBy,
  CreatedAt,
  @Consumption.hidden: true
  LastChangedBy,
  @Consumption.hidden: true
  LastChangedAt,
  LocalLastChangedAt,
  @Consumption.hidden: true
  SingletonID,
  _PtpStudioSitesAll : redirected to parent Z_C_PTP_StudioSite_S
  
}
