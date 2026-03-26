/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_I_RTR_CUST_CC_VH-------------------------------*
*CDS Description : Search Help for COmpany Code--------------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Zuber Khan (TM6533) 20250408--------DS4K901387--------------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value help for Company Code'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_RTR_CUST_CC_VH
  as select distinct from I_CompanyCode
{

      @EndUserText.label: 'Company Code'
  key CompanyCode,
      CompanyCodeName,
      Country,
      Currency

}
