/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_LATESTDOCUMENTFLOW                -------------------*
*CDS Description : Latest Document flow Baisc View ----------------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Thushara Samaradiwakara (TM6389)   |  20250320     | DS4K901108       --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Latest Document flow'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_LATESTDOCUMENTFLOW
  as select from I_SDDocumentMultiLevelProcFlow
{
  key SubsequentDocument,
      SubsequentDocumentCategory,
      max(ProcessFlowLevel) as ProcessFlowLevel
}
where
  (
       SubsequentDocumentCategory = 'J'
    or SubsequentDocumentCategory = 'T'
  )
group by
  SubsequentDocument,
  SubsequentDocumentCategory
