@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
  serviceQuality: #C,
  sizeCategory: #L,
  dataClass: #MASTER
}
@EndUserText.label: 'Projection View for Z_R_PTP_STUDIOSITES'
@ObjectModel.semanticKey: [ 'PurchOrg', 'StoreLocID', 'StudioLocID' ]
define root view entity Z_C_PTP_STUDIOSITES
  provider contract transactional_query
  as projection on Z_R_PTP_STUDIOSITES
{
  key PurchOrg,
  key CompanyCode,
  key StoreLocID,
  key StudioLocID,
  LastChangedAt
  
}
