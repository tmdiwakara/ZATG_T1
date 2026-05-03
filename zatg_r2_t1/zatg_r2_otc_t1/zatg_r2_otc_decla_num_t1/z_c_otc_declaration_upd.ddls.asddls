@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view for Declaration Update'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType.serviceQuality: #D
@ObjectModel.usageType.dataClass: #MIXED
@ObjectModel.usageType.sizeCategory: #L

define root view entity Z_C_OTC_DECLARATION_UPD
provider contract transactional_query
as projection on Z_R_OTC_DECLARATION_UPD
{
    key DeliveryDocument
}
