@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@EndUserText.label: 'Projection View for Z_R_OTC_WAR_CERT_HEAD'
@ObjectModel.semanticKey: [ 'WcertNo', 'DelNo', 'Version' ]
@ObjectModel.usageType:{dataClass: #TRANSACTIONAL,serviceQuality: #X,sizeCategory: #S}
define root view entity Z_C_OTC_WAR_CERT_HEAD
  provider contract transactional_query
  as projection on Z_R_OTC_WAR_CERT_HEAD
{
  key WcertNo,
  key DelNo,
  key Version,
  WcertDate,
  ProjectName,
  Location,
  Consultant,
  MainContract,
  SubContract,
  OurRef,
  CreatedTime,
  ChangedDate,
  ChangedTime,
  LastChangedAt
  
}
