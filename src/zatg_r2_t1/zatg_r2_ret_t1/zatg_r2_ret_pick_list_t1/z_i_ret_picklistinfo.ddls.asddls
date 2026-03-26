/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_I_RET_PICKLISTINFO   --------------------------*
*CDS Description : Pick List      ---------------------------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Sandaruwan Herath (TM6653)  |  20250501  | DS4K901492-------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/

@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PICK List data view'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_RET_PICKLISTINFO
  as select from I_SalesDocumentItem as sdi
  association[0..1] to I_CustomerGroup as cg on sdi.CustomerGroup = cg.CustomerGroup
  association [1]    to I_SDProcessStatusText     as pst  on  sdi.SDProcessStatus = pst.SDProcessStatus
                                                          and pst.Language        = 'E'
  association [0..1] to I_DeliveryPriorityText    as dpt  on  sdi.DeliveryPriority = dpt.DeliveryPriority
                                                          and dpt.Language         = 'E'
  association [0..1] to I_ProductUnitOfMeasureEAN as puom on  puom.Product = sdi.Product
{
  key sdi.SalesDocument,
  key sdi.SalesDocumentItem,
      _SalesDocument.SoldToParty,
      _SalesDocument.PurchaseOrderByCustomer     as CustomerReference,
      sdi.Material,
      _SalesDocument.SlsDocIsRlvtForProofOfDeliv as DeliveryType,
      _ScheduleLine.DeliveryDate,
      dpt.DeliveryPriorityDesc                   as DeliverySlot,
      _SalesDocument.CreationDate,
      pst.SDProcessStatusDesc                    as OrderStatus,
      cg._Text.CustomerGroupName                 as CustomerGroup,
      sdi.SalesDocumentItemText                  as Description,
      puom.ProductStandardID                     as Barcode,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      sdi.NetAmount,
      sdi.TransactionCurrency,
      @Semantics.quantity.unitOfMeasure: 'OrderQuantityUnit'
      sdi.OrderQuantity,
      sdi.OrderQuantityUnit,
      sdi._Product.Brand
}
