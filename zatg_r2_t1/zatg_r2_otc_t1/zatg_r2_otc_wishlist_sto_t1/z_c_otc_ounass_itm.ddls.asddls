@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Ounass PO Item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_C_OTC_OUNASS_itm
  as projection on Z_I_OUNASSPurordITEM
{
  key Reqno,
  key ItemMat,
      PoNum,
      @Semantics.quantity.unitOfMeasure: 'uom'
      ReqQty,
      Uom,
      @Semantics.amount.currencyCode: 'Currency'
      TsfPrice,
      Currency,
      IncUpcharge,
      @Semantics.quantity.unitOfMeasure: 'uom'
      TsfQty,
      @Semantics.quantity.unitOfMeasure: 'uom'
      DeliQty,
      @Semantics.quantity.unitOfMeasure: 'uom'
      CancelQty,
      @Semantics.quantity.unitOfMeasure: 'uom'
      ShipQty,
      ItmStatus,
      ItmError,
      CreatedBy,
      CreatedAt,
      LastChangedBy,
      LastChangedAt,

      /* Associations */
      _header : redirected to parent Z_C_OTC_OUNASSPO_header
}
