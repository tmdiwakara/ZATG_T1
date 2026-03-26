@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@EndUserText.label: 'Projection View for Z_R_OTC_DCBC_CODE'
@ObjectModel.semanticKey: [ 'Lfart', 'Description', 'Website', 'CourierCode' ]
define root view entity Z_C_OTC_DCBC_CODE
  provider contract transactional_query
  as projection on Z_R_OTC_DCBC_CODE
{
  key Lfart,
  key Description,
  key Website,
  key CourierCode,
      CourierBp,
      EcomBscode,
      LospBscode,
      BrokBscode,
      ExpoCode,
      EcomBname,
      DebitCredit,
      CreatedBy,
      CreatedOn,
      CreatedAt,
      LastChangedBy,
      LastChangedAt,
      Locallastchangedat


}
