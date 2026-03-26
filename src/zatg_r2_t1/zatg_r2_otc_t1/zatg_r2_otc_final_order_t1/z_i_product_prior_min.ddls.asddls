@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Get the Minimum Priority value'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PRODUCT_PRIOR_MIN as select from Z_I_OTC_PRODUCT_PRIOR
{
    key DeliveryDocument,
    min(MinPriority) as MinPriority

}group by DeliveryDocument
