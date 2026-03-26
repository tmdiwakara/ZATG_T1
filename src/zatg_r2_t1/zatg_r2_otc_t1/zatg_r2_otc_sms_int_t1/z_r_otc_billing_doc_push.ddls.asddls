/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_R_OTC_BILLING_DOC_PUSH      -------------------------------*
*CDS Description : Billing Document Root View           -----------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Madhavi Kuruppu (TM6383)           |  20251114     | DS4K903577       --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root View for Billing Doc'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_R_OTC_BILLING_DOC_PUSH as select from I_BillingDocumentBasic
{
    
     key  BillingDocument,
     cast('' as zchar20 ) as OMScode   
}
