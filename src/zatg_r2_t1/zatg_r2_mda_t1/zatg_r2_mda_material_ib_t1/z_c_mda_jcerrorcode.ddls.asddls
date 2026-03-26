@EndUserText.label: 'Maintain Jimmy Choo Error Code Table'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
define view entity Z_C_MDA_JCERRORCODE
  as projection on Z_I_MDA_JCERRORCODE
{
  key ZeeeorCode,
  ZerrorDesc,
  ZfieldId,
  Zteam,
  CreatedBy,
  CreatedAt,
  @Consumption.hidden: true
  LastChangedBy,
  @Consumption.hidden: true
  LastChangedAt,
  LocalLastChangedAt,
  @Consumption.hidden: true
  SingletonID,
  _JimmyChooErrorCoAll : redirected to parent Z_C_MDA_JCERRORCODE_S
  
}
