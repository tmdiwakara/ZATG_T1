@EndUserText.label: 'Maintain Jimmy Choo Supplier Table'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
define view entity Z_C_PTP_JCSUPPLIER
  as projection on Z_I_PTP_JCSUPPLIER
{
  key ZjcSupplier,
      ZjcEkorg,
      Werks,
      CreatedBy,
      CreatedAt,
      LastChangedBy,
      LastChangedAt,
      @Consumption.hidden: true
      SingletonID,
      _JimmyChooSupplieAll : redirected to parent Z_C_PTP_JCSUPPLIER_S

}
