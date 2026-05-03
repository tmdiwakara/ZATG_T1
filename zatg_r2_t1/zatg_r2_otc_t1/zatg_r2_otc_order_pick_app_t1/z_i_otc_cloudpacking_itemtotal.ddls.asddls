/*-------------------------------------------------------------------------*
*                       CDS-View Change Tracking                           *
*--------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_CLOUDPACKING_ITEMTOTAL---------------------------------*
*CDS Description : Item Total for Cloud Packing App------------------------*
*--------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport----*
*Yasitha Lokunarangoda (TM6875)     |  20251015     | DS4K905786       ----*
*Description : Initial Development ----------------------------------------*
*--------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Item Total for Cloud Packing App'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_CLOUDPACKING_ITEMTOTAL
  as select from I_SalesDocumentItem    as SalesDocumentItem
    inner join   I_DeliveryDocumentItem as DeliveryDocumentItem on  SalesDocumentItem.SalesDocument     = DeliveryDocumentItem.ReferenceSDDocument
                                                                and SalesDocumentItem.SalesDocumentItem = DeliveryDocumentItem.ReferenceSDDocumentItem
    inner join   I_SalesDocument        as SalesDocument        on SalesDocument.SalesDocument = SalesDocumentItem.SalesDocument
    inner join   Z_I_PRICINGELEMENT_T2  as _PricingElement      on  _PricingElement.PricingDocument     = SalesDocument.SalesDocumentCondition
                                                                and _PricingElement.PricingDocumentItem = SalesDocumentItem.SalesDocumentItem
                                                                and _PricingElement.ConditionType       = 'PN10'
{
  key SalesDocumentItem.SalesDocument,
  key SalesDocumentItem.SalesDocumentItem,
  key DeliveryDocumentItem.DeliveryDocument,
  key DeliveryDocumentItem.DeliveryDocumentItem,
  key SalesDocument.SalesDocumentType,
  key DeliveryDocumentItem.Material,
  key _PricingElement.TransactionCurrency,
      sum(_PricingElement.ConditionRateValue) as TotalConditionRateValue,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      sum(_PricingElement.ConditionAmount)    as TotalConditionAmount
}
group by
  SalesDocumentItem.SalesDocument,
  SalesDocumentItem.SalesDocumentItem,
  DeliveryDocumentItem.DeliveryDocument,
  DeliveryDocumentItem.DeliveryDocumentItem,
  SalesDocument.SalesDocumentType,
  DeliveryDocumentItem.Material,
  _PricingElement.TransactionCurrency
