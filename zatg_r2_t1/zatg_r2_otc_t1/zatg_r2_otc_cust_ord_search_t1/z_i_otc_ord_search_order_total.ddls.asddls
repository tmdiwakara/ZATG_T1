/*-------------------------------------------------------------------------*
*                       CDS-View Change Tracking                           *
*--------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_ORD_SEARCH_ORDER_TOTAL---------------------------------*
*CDS Description : Order total for order search----------------------------*
*--------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport----*
*Yasitha Lokunarangoda (TM6875)     |  20251217     | DS4K908437       ----*
*Description : Initial Development ----------------------------------------*
*--------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Order total for order search'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_ORD_SEARCH_ORDER_TOTAL
  as select from Z_I_OTC_ORD_SEARCH_COND_AMT as ConditionAmount

{
  key ConditionAmount.SalesDocument,
      sum(ConditionAmount.TotalConditionAmount) as TotalConditionAmount
}
where
  (
       ConditionAmount.SalesDocumentType = 'ZE01'
    or ConditionAmount.SalesDocumentType = 'ZE02'
    or ConditionAmount.SalesDocumentType = 'ZE03'
    or ConditionAmount.SalesDocumentType = 'ZE04'
    or ConditionAmount.SalesDocumentType = 'ZE05'
    or ConditionAmount.SalesDocumentType = 'ZE06'
  )
group by
  ConditionAmount.SalesDocument
