@EndUserText.label: 'Maintain PPM Payment Certificate Status'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
define view entity Z_C_PPM_PaymentCert
  as projection on Z_I_PPM_PaymentCert
{
  key PcStatus,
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
  _PpmPaymentCertifAll : redirected to parent Z_C_PPM_PaymentCert_S
  
}
