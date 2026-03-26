@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Damage Incident Item Search'
@Metadata.ignorePropagatedAnnotations: true

@UI.presentationVariant: [{
    sortOrder: [{ by: 'PurchaseOrder', direction: #DESC }],
    visualizations: [{ type: #AS_LINEITEM }],
    maxItems: 10
 }]
@ObjectModel.usageType.serviceQuality: #C
@ObjectModel.usageType.dataClass: #MIXED
@ObjectModel.usageType.sizeCategory: #L

define view entity Z_I_PTP_DAMAGEITEMSEARCH_PO
  as select from I_PurchaseOrderItemAPI01 as _ekpo
    inner join   I_Product                as _mara on _mara.Product = _ekpo.Material
{
      @UI.selectionField: [{ position: 10 }]
      @UI.lineItem: [{ position: 10 }]
  key _ekpo.PurchaseOrder,
      @UI.selectionField: [{ position: 20 }]
      @UI.lineItem: [{ position: 20 }]
  key _ekpo.PurchaseOrderItem,
      @UI.selectionField: [{ position: 30 }]
      @UI.lineItem: [{ position: 30 }]
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'I_ProductSTDVH', element: 'Product' }}]
      @ObjectModel.text.element: [ 'ProductName' ]
      _mara.Product,
      _mara._Text[1:Language=$session.system_language].ProductName
}
