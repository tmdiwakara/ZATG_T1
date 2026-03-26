@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@EndUserText.label: 'Projection View for Z_R_OTC_BC_VALIDCRI'
@ObjectModel.semanticKey: [ 'Lfart', 'Description', 'Website', 'DesCountry', 'CourierCode' ]
define root view entity Z_C_OTC_BC_VALIDCRI
  provider contract transactional_query
  as projection on Z_R_OTC_BC_VALIDCRI
{

  key Lfart,
  key Description,
  key Website,
  key DesCountry,
  key CourierCode,
      CourierBp,
      Status,
      CreatedBy,
      CreatedOn,
      CreatedAt,
      LastChangedBy,
      LastChangedAt,
      Locallastchangedat

}
