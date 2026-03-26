@EndUserText.label: 'Maintain Parameters for Document Status '
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
define view entity Z_C_OTC_DOCSTPARA
  as projection on Z_I_OTC_DOCSTPARA
{
  key BoundApp,
  key DocCategory,
  key Status,
  key Param,
  key SeqNo,
  Value,
  CreatedBy,
  CreatedAt,
  LastChangedBy,
  LastChangedAt,
  @Consumption.hidden: true
  SingletonID,
  _ParametersForDocAll : redirected to parent Z_C_OTC_DOCSTPARA_S
  
}
