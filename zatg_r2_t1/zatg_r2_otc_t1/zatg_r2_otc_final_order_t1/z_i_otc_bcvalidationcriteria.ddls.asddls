@EndUserText.label: 'BC Validation Criteria'
@AccessControl.authorizationCheck: #NOT_REQUIRED
define view entity Z_I_OTC_BCVALIDATIONCRITERIA
  as select from zotc_bc_validcri
{
  key lfart              as DeliveryType,
  key description        as Description,
  key website            as Website,
  key des_country        as DestinationCountry,
  key courier_code       as CourierCode,
      courier_bp         as CourierBp,
      status             as Status,
      created_by         as CreatedBy,
      created_on         as CreatedOn,
      created_at         as CreatedAt,
      last_changed_by    as LastChangedBy,
      last_changed_at    as LastChangedAt,
      locallastchangedat as Locallastchangedat
}
