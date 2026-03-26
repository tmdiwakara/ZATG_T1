/*-------------------------------------------------------------------------*
*                       CDS-View Change Tracking                           *
*--------------------------------------------------------------------------*
*CDS Name : Z_R_OTC_SDDOCUMENT---------------------------------------------*
*CDS Description : Root view for SD Document details-----------------------*
*--------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport----*
*Yasitha Lokunarangoda (TM6875)     |  20251104     | DS4K906404       ----*
*Description : Initial Development ----------------------------------------*
*--------------------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root view for SD Document details'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}
define root view entity Z_R_OTC_SDDOCUMENT
  as select from I_SalesDocument as SalesDocument
{

  key SalesDocument.SalesDocument,
      SalesDocument.PurchaseOrderByCustomer,
      SalesDocument.SDDocumentCategory
}
