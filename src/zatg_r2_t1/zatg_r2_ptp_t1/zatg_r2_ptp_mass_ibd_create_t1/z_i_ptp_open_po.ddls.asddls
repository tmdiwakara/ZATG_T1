/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_I_PTP_OPEN_PO                                  *
*CDS Description : Interface view for Open PO                *
*------------------------------------------------------------*
*Created/Changed by        |  Date      |Change#/Transport   *
*Rishabh Agarwal (TM6751)  |  20250601  | DS4K901619         *
*Description : Interface view to get relevant views together *
*------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface view for Open PO'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #XL,
    dataClass: #MIXED
}
define view entity Z_I_PTP_OPEN_PO
  as select from I_PurchaseOrderItemAPI01 as PurchOrd
  association [1] to I_Supplier                     as _lfa1   on  $projection.supplier = _lfa1.Supplier
  association [1] to I_PurchasingGroup              as _t024   on  $projection.PurchGrp = _t024.PurchasingGroup
  association [1] to Z_I_TrdClassfctnNmbrSchmUsg_T2 as _tunos  on  $projection.Country = _tunos.Country
  association [1] to Z_I_PRODUCTTRDCLASSFCTN_T2     as _maritc on  $projection.Material = _maritc.Product
  association [1] to I_PurchasingInfoRecordApi01    as _eina   on  $projection.Material = _eina.Material
                                                               and $projection.supplier = _eina.Supplier
  association [*] to Z_I_DELIVERY_BAL_QTY           as _lips   on  $projection.PurchaseOrder = _lips.ReferenceSDDocument
                                                               and $projection.OrdItm        = _lips.ReferenceSDDocumentItem
{
  key PurchOrd.PurchaseOrder                                                       as PurchaseOrder,
  key PurchOrd.PurchaseOrderItem                                                   as OrdItm,
      PurchOrd.InternationalArticleNumber                                          as EAN11,
      PurchOrd.CountryOfOrigin                                                     as COO,
      PurchOrd._PurchaseOrder.Supplier                                             as supplier,
      PurchOrd._PurchaseOrder.PurchasingGroup                                      as PurchGrp,
      PurchOrd.Brand                                                               as Brand,
      PurchOrd.Material                                                            as Material,
      PurchOrd.PurchaseOrderItemText                                               as MaterialDesc,
      PurchOrd.Color                                                               as Color,
      PurchOrd.Size1                                                               as Size1,
      PurchOrd.ProductSeason                                                       as ProductSeason,
      PurchOrd.ProductCollection                                                   as ProductCollection,
      PurchOrd.Plant                                                               as Plant,
      PurchOrd.PlantName                                                           as PlantDesc,
      PurchOrd.StorageLocation                                                     as Sloc,
      PurchOrd.SlocName                                                            as SlocName,
      PurchOrd.DocumentCurrency                                                    as Currency,
      @Semantics.amount.currencyCode: 'Currency'
      PurchOrd.NetPriceAmount                                                      as NetPrice,
      PurchOrd.PurchaseOrderQuantityUnit                                           as QuantityUnit,
      @Semantics.quantity.unitOfMeasure: 'QuantityUnit'
      PurchOrd.OrderQuantity                                                       as OrderQty,
      @Semantics.quantity.unitOfMeasure: 'QuantityUnit'
      (PurchOrd.OrderQuantity - PurchOrd._PurOrdScheduleLine.RoughGoodsReceiptQty) as OpenQty,
      @Semantics.quantity.unitOfMeasure: 'QuantityUnit'
      (PurchOrd.OrderQuantity - _lips.ActualDeliveryQuantity )                     as BalanceQty,
      PurchOrd._PurOrdScheduleLine.ScheduleLineDeliveryDate                        as PODelDate,
      PurchOrd.PurchasingDocumentDeletionCode                                      as ItmDeletionInd,
      PurchOrd.IsCompletelyDelivered                                               as IsCompletelyDelivered,
      PurchOrd.Country                                                             as Country,
      PurchOrd.SupplierConfirmationControlKey                                      as ConfirmationKey,
      /* Associations */
      PurchOrd._PurchaseOrder,
      PurchOrd._PurOrdAcctAssignment,
      PurchOrd._PurOrdScheduleLine,
      PurchOrd.UnlimitedOverdeliveryIsAllowed                                      as UnlimitedOverdeliveryIsAllowed,
      PurchOrd.OverdelivTolrtdLmtRatioInPct                                        as OverdelivTolrtdLmtRatioInPct,
      _lfa1,
      _t024,
      _tunos,
      _maritc,
      _eina,
      _lips
}
