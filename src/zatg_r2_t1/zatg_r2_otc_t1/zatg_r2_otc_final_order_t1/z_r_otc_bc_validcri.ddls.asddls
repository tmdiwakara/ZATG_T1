@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: '##GENERATED Main BC Validation Criteria'
define root view entity Z_R_OTC_BC_VALIDCRI
  as select from zotc_bc_validcri as BcValid
{
  key lfart              as Lfart,
  key description        as Description,
  key website            as Website,
  key des_country        as DesCountry,
  key courier_code       as CourierCode,
      courier_bp         as CourierBp,
      status             as Status,
      @Semantics.user.createdBy: true
      created_by         as CreatedBy,
      created_on         as CreatedOn,
      @Semantics.systemDateTime.createdAt: true
      created_at         as CreatedAt,
      @Semantics.user.localInstanceLastChangedBy: true
      last_changed_by    as LastChangedBy,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      last_changed_at    as LastChangedAt,
      @Semantics.systemDateTime.lastChangedAt: true
      locallastchangedat as Locallastchangedat

}
