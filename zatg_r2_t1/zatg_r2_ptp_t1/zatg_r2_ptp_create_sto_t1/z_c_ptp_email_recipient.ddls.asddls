@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
  serviceQuality: #C,
  sizeCategory: #S,
  dataClass: #MASTER
}
@EndUserText.label: 'Projection View for Z_R_PTP_EMAIL_RECIPIENT'
@ObjectModel.semanticKey: [ 'StudioLocID' ]
define root view entity Z_C_PTP_EMAIL_RECIPIENT
  provider contract transactional_query
  as projection on Z_R_PTP_EMAIL_RECIPIENT
{
  key StudioLocID,
  EmailAddress,
  LastChangedAt
  
}
