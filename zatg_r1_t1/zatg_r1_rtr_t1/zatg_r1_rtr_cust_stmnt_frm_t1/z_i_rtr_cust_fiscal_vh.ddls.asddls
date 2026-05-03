/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_I_RTR_CUST_FISCAL_VH---------------------------*
*CDS Description : Search Help for Fiscal Year---------------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Zuber Khan (TM6533) 20250408--------DS4K901387--------------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value help for Fiscal Year'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_RTR_CUST_FISCAL_VH
  as select distinct from I_JournalEntry
{
      @EndUserText.label: 'Fiscal Year'
  key FiscalYear
}
where
  FiscalYear <> '0000'
