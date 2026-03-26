/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_R_RTL_COMP_TAXCODE-----------------------------*
*CDS Description : Consumption View for Company Code and its-*
*Tax Codes---------------------------------------------------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Zuber Khan (TM6533)----20250418--------DS4K901488-----------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/

@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CompanyTaxCode Projection View'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType.serviceQuality: #P
@ObjectModel.usageType.sizeCategory: #S
@ObjectModel.usageType.dataClass: #MASTER

define root view entity Z_C_RTL_COMP_TAXCODE
    provider contract transactional_query
    as projection on Z_R_RTL_COMP_TAXCODE
{
  key ValuationArea,
      CompanyCode,
      VATRegistration,
      Description
}
