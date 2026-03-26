@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Damage Incident Item Search MATDOC'
@Metadata.ignorePropagatedAnnotations: true

@UI.presentationVariant: [{
    sortOrder: [{ by: 'MaterialDocumentYear', direction: #DESC }],
    visualizations: [{ type: #AS_LINEITEM }],
    maxItems: 10
 }]
@ObjectModel.usageType.serviceQuality: #C
@ObjectModel.usageType.dataClass: #MIXED
@ObjectModel.usageType.sizeCategory: #L

define view entity Z_I_PTP_DAMAGEITEMSEARCH_MATDC
  as select from    I_MaterialDocumentItem_2 as matdoc
    inner join      I_Product                as _mara on _mara.Product = matdoc.Material
    left outer join Z_I_PTP_DAMAGEWHHU       as _HU   on matdoc.WarehouseDocument = _HU.WarehouseTask
{
      @UI.selectionField: [{ position: 10 }]
      @UI.lineItem: [{ position: 10 }]
  key matdoc.MaterialDocumentYear,
      @UI.selectionField: [{ position: 20 }]
      @UI.lineItem: [{ position: 20 }]
  key matdoc.MaterialDocument,
      @UI.selectionField: [{ position: 30 }]
      @UI.lineItem: [{ position: 30 }]
  key matdoc.MaterialDocumentItem,
      @UI.selectionField: [{ position: 40 }]
      @UI.lineItem: [{ position: 40 }]
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'I_ProductSTDVH', element: 'Product' }}]
      @ObjectModel.text.element: [ 'ProductName' ]
      matdoc.Material as Product,
      @UI.selectionField: [{ position: 50 }]
      @UI.lineItem: [{ position: 50 }]
      _HU.HandlingUnit,
      @UI.hidden: true
      _mara._Text[1:Language=$session.system_language].ProductName
}
where
  matdoc.Material is not initial
