@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Damage Incident Item Search Delivery'
@Metadata.ignorePropagatedAnnotations: true

@UI.presentationVariant: [{
    sortOrder: [{ by: 'DeliveryDocument', direction: #DESC }],
    visualizations: [{ type: #AS_LINEITEM }],
    maxItems: 10
 }]
@ObjectModel.usageType.serviceQuality: #D
@ObjectModel.usageType.dataClass: #MIXED
@ObjectModel.usageType.sizeCategory: #L

define view entity Z_I_PTP_DAMAGEITEMSEARCH_DELV
  as select from I_DeliveryDocumentItem as _lips
    inner join   I_Product              as _mara on _mara.Product = _lips.Material
{
      @UI.selectionField: [{ position: 10 }]
      @UI.lineItem: [{ position: 10 }]
  key _lips.DeliveryDocument,
      @UI.selectionField: [{ position: 20 }]
      @UI.lineItem: [{ position: 20 }]
  key _lips.DeliveryDocumentItem,
      @UI.selectionField: [{ position: 30 }]
      @UI.lineItem: [{ position: 30 }]
      @ObjectModel.text.element: [ 'ProductName' ]
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'I_ProductSTDVH', element: 'Product' }}]
      _lips.Material as Product,
      @UI.selectionField: [{ position: 40 }]
      @UI.lineItem: [{ position: 40 }]
      _lips.SDDocumentCategory,

      _mara._Text[1:Language=$session.system_language].ProductName
}
where
  _lips.Material is not initial
