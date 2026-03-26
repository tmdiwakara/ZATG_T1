@AbapCatalog.sqlViewName: 'ZFIXEDEXCHRATE'
@AbapCatalog.compiler.compareFilter: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface View for Fixed Exchange Rate'
@Metadata.ignorePropagatedAnnotations: true
define view Z_I_CA_FIXEDEXCHRATE
  as select from zca_mfer
{
  key fsh_season      as season,
  key fcurr           as FromCurrency,
  key tcurr           as ToCurrency,
  key gdatu           as ValidFromDate,
      kursp           as Exch_rate,
      bisdat          as ValidToDate,
      @Semantics.user.createdBy: true
      created_by      as CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      created_at      as CreatedAt,
      @Semantics.user.lastChangedBy: true
      last_changed_by as LastChangedBy,
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at as LastChangedAt
}
