/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_I_OTC_SALESORGINFO   --------------------------*
*CDS Description : Get Sales Org. ---------------------------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Sandaruwan Herath (TM6653)  |  20250520  | DS4K901646-------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/

@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Get Sales Organization info'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_SALESORGINFO
  as select from I_Plant
{
  key SalesOrganization,
  key Plant             as Plant,
  key cast('' as bukrs) as CompanyCode

}
union all select from I_SalesOrganization
{
  key SalesOrganization,
  key cast('' as werks_d) as Plant,
  key CompanyCode         as CompanyCode
}
