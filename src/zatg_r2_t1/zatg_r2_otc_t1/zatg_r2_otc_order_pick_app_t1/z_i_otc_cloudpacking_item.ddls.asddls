/*-------------------------------------------------------------------------*
*                       CDS-View Change Tracking                           *
*--------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_CLOUDPACKING_ITEM--------------------------------------*
*CDS Description : Item details for Cloud Packing App----------------------*
*--------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport----*
*Yasitha Lokunarangoda (TM6875)     |  20251015     | DS4K905786       ----*
*Description : Initial Development ----------------------------------------*
*--------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Item details for Cloud Packing App'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_CLOUDPACKING_ITEM
  as select from I_SalesDocumentItem    as SalesDocumentItem
    inner join   I_SalesDocument        as SalesDocument        on SalesDocument.SalesDocument = SalesDocumentItem.SalesDocument
    inner join   I_DeliveryDocumentItem as DeliveryDocumentItem on  SalesDocumentItem.SalesDocument     = DeliveryDocumentItem.ReferenceSDDocument
                                                                and SalesDocumentItem.SalesDocumentItem = DeliveryDocumentItem.ReferenceSDDocumentItem

  association [0..1] to Z_R_OTC_ECOMCANCELLATION              as _EcomCancellation on  _EcomCancellation.SalesOrder         = $projection.SalesDocument
                                                                                   and _EcomCancellation.SalesOrderLineItem = $projection.SalesDocumentItem
  association [0..1] to I_ProductUnitOfMeasureEAN             as _ProductUOM       on  _ProductUOM.Product                       = DeliveryDocumentItem.Product
                                                                                   and _ProductUOM.InternationalArticleNumberCat = 'UC'
  association [0..1] to Z_I_OTC_CLOUDPACKING_ITEMTOTAL        as _ItemTotal        on  _ItemTotal.SalesDocument     = $projection.SalesDocument
                                                                                   and _ItemTotal.SalesDocumentItem = $projection.SalesDocumentItem
  association [0..1] to Z_I_OTC_CLOUDPACKING_DISCTOTAL        as _DiscountTotal    on  _DiscountTotal.SalesDocument     = $projection.SalesDocument
                                                                                   and _DiscountTotal.SalesDocumentItem = $projection.SalesDocumentItem
  association [0..1] to Z_I_OTC_CLOUDPACKING_TAXTOTAL         as _TaxTotal         on  _TaxTotal.SalesDocument     = $projection.SalesDocument
                                                                                   and _TaxTotal.SalesDocumentItem = $projection.SalesDocumentItem

  association        to parent Z_R_OTC_CLOUDPACKING_ECOMORDER as _EcomOrder        on  _EcomOrder.SalesDocument    = $projection.SalesDocument
                                                                                   and _EcomOrder.DeliveryDocument = $projection.DeliveryDocument
{
  key SalesDocumentItem.SalesDocument,
  key SalesDocumentItem.SalesDocumentItem,
  key DeliveryDocumentItem.DeliveryDocument,
  key DeliveryDocumentItem.DeliveryDocumentItem,
      DeliveryDocumentItem.Material                                           as Material,
      DeliveryDocumentItem.DeliveryDocumentItemCategory                       as ItemCategory,
      DeliveryDocumentItem.MaterialType                                       as MaterialType,
      SalesDocumentItem.ZZ1_PACKAGETYPE_SDI                                   as PackagingType,
      SalesDocumentItem.ZZ1_GIFTWRP_SDI                                       as GiftWrapID,
      SalesDocumentItem.ZZ1_PROID_SDI                                         as PromoID,
      cast('' as abap.char(255))                                              as PromoDesc,
      SalesDocumentItem.SalesDocumentItemText,
      _ProductUOM.ProductStandardID                                           as ItemUPC,
      @Semantics.quantity.unitOfMeasure: 'DeliveryQuantityUnit'
      DeliveryDocumentItem.ActualDeliveryQuantity,
      DeliveryDocumentItem.DeliveryQuantityUnit,
      @Semantics.quantity.unitOfMeasure: 'OrderQuantityUnit'
      SalesDocumentItem.OrderQuantity                                         as OrderQuantity,
      SalesDocumentItem.OrderQuantityUnit,
      @Semantics.amount.currencyCode: 'CancelledQuantityUnit'
      _EcomCancellation.OrderQty                                              as CancelledQuantity,
      _EcomCancellation.OrderQtyUnit                                          as CancelledQuantityUnit,
      cast( SalesDocumentItem.NetAmount as abap.dec(24,2))                    as ItemTotal,
      cast( _DiscountTotal.TotalConditionRateValue as abap.dec(24,2))         as DiscountTotal,
      cast( SalesDocumentItem.TaxAmount as abap.dec(24,2))                    as TaxTotal,
      SalesDocument.TransactionCurrency                                       as CurrencyCode,
      SalesDocumentItem.AdditionalMaterialGroup2                              as ReturnFlag,
      case when SalesDocumentItem.ZZ1_IS_GIFT_SDI = 'X' then 'Y' else 'N' end as IsGift,

      _EcomOrder
}
where
      SalesDocumentItem.SalesDocumentRjcnReason != 'ZF'
  and SalesDocumentItem.SalesDocumentRjcnReason != 'ZB'
  and SalesDocumentItem.SalesDocumentRjcnReason != 'ZP'
