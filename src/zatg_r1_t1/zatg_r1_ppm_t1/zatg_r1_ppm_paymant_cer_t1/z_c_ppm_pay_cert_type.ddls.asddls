@EndUserText.label: 'Maintain PPM Payment Certificate Type'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
define view entity Z_C_PPM_PAY_CERT_TYPE
  as projection on Z_I_PPM_PAY_CERT_TYPE
{
  key PcType,
  Descr,
  CreatedBy,
  CreatedAt,
  @Consumption.hidden: true
  LastChangedBy,
  @Consumption.hidden: true
  LastChangedAt,
  LocalLastChangedAt,
  @Consumption.hidden: true
  SingletonID,
  _PpmPaymentCertifAll : redirected to parent Z_C_PPM_PAY_CERT_TYPE_S
  
}
