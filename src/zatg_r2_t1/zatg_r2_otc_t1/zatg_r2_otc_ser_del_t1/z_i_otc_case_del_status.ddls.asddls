/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_CASE_DEL_STATUS-----------------------------------------*
*CDS Description : Case Last Mile Delivery Status---------------------*
*------------------------------------------------------------------------*
*Created/Changed by         | ----Date------| Change#/Transport--*
*Karthik M (TM6382)         |  20250826     | DS4K903901
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Case Last Mile Delivery Status'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_CASE_DEL_STATUS as select from z_i_otc_deliverystatus as main
   inner join Z_I_OTC_FILTER_CASE_DRS as FilterCaseID
   on main.Deliveryno = FilterCaseID.Deliveryno
      and main.EventCode = FilterCaseID.EventCode
      and main.StepCounter = FilterCaseID.MinStepCounter  
association [1..*] to Z_I_CA_PARAMETER         as _param    on  _param.ActionCode  = 'DISPLAY'

{
    key main.Deliveryno,
    key main.Awbnumber,
    key main.StepCounter,
    main.EventCode,
    main.EventDescription,
    main.DeliveryHub,
    main.FailureReason,
    main.CaseID,
    _param
 }

