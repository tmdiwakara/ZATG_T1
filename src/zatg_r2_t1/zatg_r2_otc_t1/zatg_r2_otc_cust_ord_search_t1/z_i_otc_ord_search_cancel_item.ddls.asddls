/*-------------------------------------------------------------------------*
*                       CDS-View Change Tracking                           *
*--------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_ORD_SEARCH_CANCEL_ITEM---------------------------------*
*CDS Description : Cancellation items for order search---------------------*
*--------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport----*
*Yasitha Lokunarangoda (TM6875)     |  20251217     | DS4K908437       ----*
*Description : Initial Development ----------------------------------------*
*--------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Cancellation items for order search'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_ORD_SEARCH_CANCEL_ITEM
  as select from I_SalesDocumentItem as SalesDocumentItem
    inner join   I_SalesDocument     as SalesDocument on SalesDocumentItem.SalesDocument = SalesDocument.SalesDocument
{
  key SalesDocumentItem.SalesDocument,
  key SalesDocumentItem.SalesDocumentItem,
      SalesDocumentItem.SalesDocumentItemCategory as ItemCategory,
      SalesDocumentItem.Material                  as ProductID,
      SalesDocumentItem.OrderQuantityUnit         as ItemQuantityUnit,
      @Semantics.quantity.unitOfMeasure: 'ItemQuantityUnit'
      SalesDocumentItem.OrderQuantity             as ItemQuantity

}
where
      SalesDocumentItem.SalesDocumentRjcnReason   =  'C'
  and SalesDocumentItem.SalesDocumentItemCategory <> 'ZTAX'
