@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Product Priority'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_PRODUCT_PRIOR as 
select from Z_I_OTC_DANGEROUS_PRODUCT as prod
  inner join Z_I_OTC_PROD_PRIORTY as prio
    on prod.ProductType = prio.ProductType
{
  key prod.DeliveryDocument,    
      min(prio.Priority) as MinPriority,
      prod.ProductType
//      prio.Priority

}
group by prod.DeliveryDocument, prod.ProductType
