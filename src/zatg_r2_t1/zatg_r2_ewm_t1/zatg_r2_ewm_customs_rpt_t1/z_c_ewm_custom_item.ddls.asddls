@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Custom Data Item'
@Metadata.ignorePropagatedAnnotations: true
define view entity Z_C_EWM_CUSTOM_ITEM
  as projection on Z_I_EWM_CUSTOM_ITEM

{
  key WarehouseNumber,
  key CustomReferenceNumber,
  key CustomReferenceType,
  key DutyPaidIndicator,
  key Product,
  key PartyEntitledDispose,
  key ParentGuid,
  key ItemSeqno,

      DeliveryNumber,
      ItemNum,
      WarehouseTask,
      TransactionType,

      @Semantics.quantity.unitOfMeasure: 'Uom'
      Quantity,
      Uom,
      ChangedAt,
      TransportationUnit,
      CreatedBy,
      ChangedBy,
      ProductDescription,
      
      @Semantics.amount.currencyCode: 'Currency'
      Price,
      HsCode,
      CountryOrigin,
      Currency,

      /* Associations */
      _CustomHead : redirected to parent Z_C_EWM_CUSTOM_HEAD
}
