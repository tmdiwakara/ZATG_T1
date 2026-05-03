@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Original Contract - Min DateTime'
@Metadata.ignorePropagatedAnnotations: true
define view entity Z_I_PPM_ORIGINALCONTRACT_BTIME
  as select from I_PurchaseOrderItemAPI01 as poi
{
  key poi.PurchaseOrder,
  
      min( concat( cast(poi.PurchasingDocumentCreationDate as abap.char(8)), 
                   cast(poi.PurchasingDocumentCreationTime as abap.char(6)) ) ) as MinDateTime
}
where
  poi.PurchasingDocumentDeletionCode is initial
group by
  poi.PurchaseOrder
