/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_I_OTC_Customer_VH   ---------------------------*
*CDS Description : Declaration info from S4H to LMD ---------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Sandaruwan Herath (TM6653)  |  20250716  | DS4K902360-------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Customer Value help for Email'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Search.searchable: true
define view entity Z_I_OTC_CUSTEMAIL_VH
  as select from I_Customer
//Below code commented by TM6701 as suggested by FC
//  as select from I_CustSalesPartnerFunc as custFunc
//    inner join   I_Customer             as cust on custFunc.Customer = cust.Customer
{
          @Search.defaultSearchElement: true
          @Search.fuzzinessThreshold: 0.8
          @Search.ranking: #HIGH
  key     Customer,
          BusinessPartnerName1
} 
//where custFunc.PartnerFunction = 'ZF' or custFunc.PartnerFunction = 'ZR'
