@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Original Contract'
@Metadata.ignorePropagatedAnnotations: true
define view entity Z_I_PPM_ORIGINALCONTRACT
  as select from I_PurchaseOrderItemAPI01       as main
    inner join   Z_I_PPM_ORIGINALCONTRACT_BTIME as _FirstRecord 
      on  main.PurchaseOrder = _FirstRecord.PurchaseOrder
      and _FirstRecord.MinDateTime = concat( cast(main.PurchasingDocumentCreationDate as abap.char(8)), 
                  cast(main.PurchasingDocumentCreationTime as abap.char(6)) )
{
  key main.PurchaseOrder,
      min(main.PurchaseOrderItem)              as MinPurchaseOrderItem,
      main.PurchasingDocumentCreationDate      as MinCreationDate,
      main.PurchasingDocumentCreationTime      as MinCreationTime
}
where
  main.PurchasingDocumentDeletionCode is initial
group by
  main.PurchaseOrder,
  main.PurchasingDocumentCreationDate,
  main.PurchasingDocumentCreationTime
