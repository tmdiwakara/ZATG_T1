@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@EndUserText.label: 'Projection View for Z_R_OTC_WAR_CERT_ITEM'
@ObjectModel.semanticKey: [ 'WcertNo', 'DelNo', 'DelItemNo', 'Version' ]
@ObjectModel.usageType:{dataClass: #TRANSACTIONAL,serviceQuality: #X,sizeCategory: #S}
define root view entity Z_C_OTC_WAR_CERT_ITEM
  provider contract transactional_query
  as projection on Z_R_OTC_WAR_CERT_ITEM
{
  key  WcertNo,
  key DelNo,
  key Item,
  key Version,
      DelItemNo,
  WarrantyType,
  WarrantyMonths,
  WarrantySdate,
  WarrantyEdate,
  CreatedTime,
  ChangedDate,
  ChangedTime,
  LastChangedAt
  
}
