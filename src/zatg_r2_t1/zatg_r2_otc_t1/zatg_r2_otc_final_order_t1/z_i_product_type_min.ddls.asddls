@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Get ProductTYpe value min'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PRODUCT_TYPE_MIN as select from Z_I_PRODUCT_PRIOR_MIN as _min
inner join Z_I_OTC_PROD_PRIORTY as _productype
on _productype.Priority = _min.MinPriority
{
    key _min.DeliveryDocument,
    _min.MinPriority,
    _productype.ProductType
}
