@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Damage Incident Item'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType.serviceQuality: #C
@ObjectModel.usageType.dataClass: #MIXED
@ObjectModel.usageType.sizeCategory: #L

define view entity Z_C_PTP_DAMAGEINCIDENTITEM
  as projection on Z_I_PTP_DAMAGEINCIDENTITEM
{
  key IncidentID,
  key ItemNo,
      Material,
      MaterialDesc,
      PurchaseOrder,
      PurchaseOrderItem,
      SalesOrder,
      SalesOrderItem,
      DeliveryDocument,
      DeliveryDocumentItem,
      MaterialDocument,
      MaterialDocumentYear,
      MaterialDocumentItem,
      @ObjectModel.text.element: [ 'BrandName' ]
      Brand,
      BrandName,
      Color,
      ProductSize,
      UoM,
      @Semantics.quantity.unitOfMeasure : 'UoM'
      QtyDamaged,
      Batch,
      VendorMatNo,
      HUId,
      DamageCode,
      DamageDesc,
      AttachmentID,
      IsDeleted,
      IncidentStatus,
      AttachmentMode,

      @ObjectModel.text.element: [ 'CreatedbyName' ]
      Createdby,
      CreatedbyName,
      Createdat,
      @ObjectModel.text.element: [ 'LastchangedbyName' ]
      Lastchangedby,
      LastchangedbyName,
      Lastchangedat,

      _IncHDR : redirected to parent Z_C_PTP_DAMAGEINCIDENTHEADER
}
