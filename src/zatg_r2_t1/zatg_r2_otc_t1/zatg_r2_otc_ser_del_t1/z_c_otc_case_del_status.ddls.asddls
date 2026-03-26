/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_C_OTC_CASE_DEL_STATUS-----------------------------------------*
*CDS Description : Consumption view of CaseID Status---------------------*
*------------------------------------------------------------------------*
*Created/Changed by         | ----Date------| Change#/Transport--*
*Karthik M (TM6382)         |  20250826     | DS4K903901
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view for Case id Status'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_C_OTC_CASE_DEL_STATUS 
provider contract transactional_query
 as projection on  Z_R_OTC_CASE_DEL_STATUS
{
    key Deliveryno,
    EventCode,
    DeliveryHub,
    FailureReason,
    CaseID,
    EcomOrder,
    Brand,
    FeedBackType,
    Category,
    SubCateogry,
    Origin,
    InteractionType,
    EventDescription
}
