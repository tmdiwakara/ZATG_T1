@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help for Deliver Document'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{dataClass: #TRANSACTIONAL,serviceQuality: #X,sizeCategory: #S}
@Search.searchable: true
define view entity Z_I_OTC_Wcert_DelDocVH
  as select distinct from Z_R_OTC_WAR_CERT_HEAD as HEAD 
    right outer join     I_DeliveryDocument    as Deli  on Deli.DeliveryDocument = HEAD.DelNo
{         
 //@Consumption.filter.hidden: true
//  @Consumption.filter.multipleSelections: true
  //@UI.hidden: true
  //@EndUserText.label: 'Wcert No'
 // key max(HEAD.Version) as Version,
   @Consumption.filter.multipleSelections: false
  @EndUserText.label: 'Delivery Document'
  //@Consumption.filter.selectionType: #INTERVAL
  @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Search.ranking: #HIGH
  key Deli.DeliveryDocument as DeliveryDocument

}
//group by Deli.DeliveryDocument
