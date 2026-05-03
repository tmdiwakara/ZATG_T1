/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_FILTER_CASE_DRS-----------------------------------------*
*CDS Description : Filter the case DRS events records---------------------*
*------------------------------------------------------------------------*
*Created/Changed by         | ----Date------| Change#/Transport--*
*Karthik M (TM6382)         |  20250826     | DS4K903901
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Filter the case drs event records'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_FILTER_CASE_DRS as select from z_i_otc_deliverystatus 
{
    
    key Deliveryno,
    key EventCode,
    min(StepCounter) as MinStepCounter
}
where EventCode = 'DRS'
and   FailureReason = 'INCORRECT ADDRESS' or  FailureReason = 'INCORRECT PHONE NUMBER' or FailureReason = 'INCOMPLETE PHONE NUMBER' 
group by Deliveryno, EventCode
