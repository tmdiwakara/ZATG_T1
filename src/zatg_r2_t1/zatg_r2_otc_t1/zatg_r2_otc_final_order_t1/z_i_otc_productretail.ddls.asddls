@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'FIrst Material Get from country'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_PRODUCTRETAIL as select from I_DeliveryDocument as _Del
 left outer join I_DeliveryDocumentItem as _DelItem
      on _Del.DeliveryDocument = _DelItem.DeliveryDocument
    left outer join I_ProductRetail as _maw1
      on _DelItem.Material = _maw1.Product
 left outer join Z_I_EWM_PRODUCT_PLANT as _marc
      on _DelItem.Material = _marc.Product
      and _DelItem.Plant = _marc.Plant
      
{
    key _Del.DeliveryDocument,
        _DelItem.Material,
        _marc.CountryOfOrigin,
        _maw1.CountryOfOrigin as RetCountry
    
} 
where _DelItem.DeliveryDocumentItem = '000010'
