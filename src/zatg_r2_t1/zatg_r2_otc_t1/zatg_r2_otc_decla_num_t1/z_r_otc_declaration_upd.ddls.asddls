@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root view for Declaration Details Update'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType.serviceQuality: #D
@ObjectModel.usageType.dataClass: #MIXED
@ObjectModel.usageType.sizeCategory: #L

define root view entity Z_R_OTC_DECLARATION_UPD
as select distinct from Z_I_OTC_OUTBDELIVERY as DelvDoc

{
    
key DelvDoc.DeliveryDocument

}
