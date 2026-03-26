@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Damage Incident Item Search SO'
@Metadata.ignorePropagatedAnnotations: true

@UI.presentationVariant: [{
    sortOrder: [{ by: 'SalesDocument', direction: #DESC }],
    visualizations: [{ type: #AS_LINEITEM }],
    maxItems: 10
 }]
@ObjectModel.usageType.serviceQuality: #C
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
@ObjectModel.usageType.sizeCategory: #L

define view entity Z_I_PTP_DAMAGEITEMSEARCH_SO
  as select from I_SalesDocumentItem
{
      @UI.selectionField: [{ position: 10 }]
      @UI.lineItem: [{ position: 10 }]
  key SalesDocument,
      @UI.selectionField: [{ position: 20 }]
      @UI.lineItem: [{ position: 20 }]
  key SalesDocumentItem,
      @UI.selectionField: [{ position: 30 }]
      @UI.lineItem: [{ position: 30 }]
      @ObjectModel.text.element: [ 'ProductName' ]
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'I_ProductSTDVH', element: 'Product' }}]
      Product,
      @UI.hidden: true
      _ProductText[1:Language=$session.system_language].ProductName
}
