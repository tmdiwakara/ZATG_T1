/*-------------------------------------------------------------------------*
*                       CDS-View Change Tracking                           *
*--------------------------------------------------------------------------*
*CDS Name : Z_C_OTC_CLOUDPACKING_ITEM--------------------------------------*
*CDS Description : Consumption view for Cloud Packing App Item details-----*
*--------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport----*
*Yasitha Lokunarangoda (TM6875)     |  20251015     | DS4K905786       ----*
*Description : Initial Development ----------------------------------------*
*--------------------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view for Cloud Packing App Item details'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}
define view entity Z_C_OTC_CLOUDPACKING_ITEM
  as projection on Z_I_OTC_CLOUDPACKING_ITEM

{
  key     SalesDocument,
  key     SalesDocumentItem,
  key     DeliveryDocument,
  key     DeliveryDocumentItem,
          Material,
          ItemCategory,
          MaterialType,
          PackagingType,
          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_OTC_CLOUDPACKING_CALC'
  virtual GiftMessage : abap.char(255),
          GiftWrapID,
          PromoID,
          PromoDesc,
          SalesDocumentItemText,
          ItemUPC,
          @Semantics.quantity.unitOfMeasure: 'DeliveryQuantityUnit'
          ActualDeliveryQuantity,
          DeliveryQuantityUnit,
          @Semantics.quantity.unitOfMeasure: 'OrderQuantityUnit'
          OrderQuantity,
          OrderQuantityUnit,
          @Semantics.amount.currencyCode: 'CancelledQuantityUnit'
          CancelledQuantity,
          CancelledQuantityUnit,
          ItemTotal,
          DiscountTotal,
          TaxTotal,
          CurrencyCode,
          ReturnFlag,
          IsGift,

          _EcomOrder : redirected to parent Z_C_OTC_CLOUDPACKING_ECOMORDER
}
