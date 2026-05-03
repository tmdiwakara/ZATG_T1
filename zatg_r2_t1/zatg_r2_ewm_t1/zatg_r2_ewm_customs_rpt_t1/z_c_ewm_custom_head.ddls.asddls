@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Custom Data header'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_C_EWM_CUSTOM_HEAD
  provider contract transactional_query
  as projection on Z_I_EWM_CUSTOM_HEAD
{
  key WarehouseNumber,
  key CustomReferenceNumber,
  key CustomReferenceType,
  key DutyPaidIndicator,
  key Product,
  key PartyEntitledDispose,
  key ParentGuid,

      DeliveryNumber,
      Status,
      CreatedAt,
      ChangedAt,

      @Semantics.quantity.unitOfMeasure: 'Uom'
      PlannedQuantity,
      @Semantics.quantity.unitOfMeasure: 'Uom'
      ReceivedQuantity,
      @Semantics.quantity.unitOfMeasure: 'Uom'
      ShippedQuantity,
      @Semantics.quantity.unitOfMeasure: 'Uom'
      AdjustmentQuantity,
      @Semantics.quantity.unitOfMeasure: 'Uom'
      AvailableQuantity,

      Uom,
      CreatedBy,
      ChangedBy,
      ProductDescription,
      
      @Semantics.amount.currencyCode: 'Currency'
      Price,
      HsCode,
      CountryOrigin,
      Currency,
      /* Associations */
      _CustomItem : redirected to composition child Z_C_EWM_CUSTOM_ITEM
}
