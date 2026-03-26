@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root View for Fixed Exchange Rate'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #A,
    sizeCategory: #L,
    dataClass: #TRANSACTIONAL
}
define root view entity Z_R_CA_FIXEDEXCHRATE
  as select from Z_I_CA_FIXEDEXCHRATE
{
  key season,
  key FromCurrency,
  key ToCurrency,
  key ValidFromDate,
      Exch_rate,
      ValidToDate,
      @Semantics.user.createdBy: true
      CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      CreatedAt,
      @Semantics.user.lastChangedBy: true
      LastChangedBy,
      @Semantics.systemDateTime.lastChangedAt: true
      LastChangedAt
}
