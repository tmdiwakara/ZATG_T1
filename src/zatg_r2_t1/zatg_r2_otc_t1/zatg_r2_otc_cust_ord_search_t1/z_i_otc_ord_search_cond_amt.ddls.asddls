/*-------------------------------------------------------------------------*
*                       CDS-View Change Tracking                           *
*--------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_ORD_SEARCH_COND_AMT------------------------------------*
*CDS Description : Condition amount for order search-----------------------*
*--------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport----*
*Yasitha Lokunarangoda (TM6875)     |  20251217     | DS4K908437       ----*
*Description : Initial Development ----------------------------------------*
*--------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Tax total for order search'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_ORD_SEARCH_COND_AMT
  as select from I_SalesDocumentItem   as SalesDocumentItem
    inner join   I_SalesDocument       as SalesDocument  on SalesDocument.SalesDocument = SalesDocumentItem.SalesDocument
    inner join   Z_I_PRICINGELEMENT_T2 as PricingElement on  PricingElement.PricingDocument     = SalesDocument.SalesDocumentCondition
                                                         and PricingElement.PricingDocumentItem = SalesDocumentItem.SalesDocumentItem

{
  key SalesDocumentItem.SalesDocument,
  key SalesDocumentItem.SalesDocumentItem,
  key PricingElement.ConditionType,
      cast( sum(PricingElement.ConditionAmount) as abap.dec( 15, 2 ) )    as TotalConditionAmount,
      cast( sum(PricingElement.ConditionRateValue) as abap.dec( 24, 9 ) ) as TotalConditionRateValue,
      max( SalesDocument.SalesDocumentType )                              as SalesDocumentType
}
where
  SalesDocumentItem.SalesDocumentRjcnReason is initial
group by
  SalesDocumentItem.SalesDocument,
  SalesDocumentItem.SalesDocumentItem,
  PricingElement.ConditionType
