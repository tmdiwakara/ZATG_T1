/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_R_RTL_COMP_TAXCODE-----------------------------*
*CDS Description : Root View for Company Code & its Tax Codes*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Zuber Khan (TM6533)----20250418--------DS4K901488-----------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/

@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CompanyTaxCode Root View'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType.serviceQuality: #P
@ObjectModel.usageType.sizeCategory: #S
@ObjectModel.usageType.dataClass: #MASTER

define root view entity Z_R_RTL_COMP_TAXCODE
  as select from Z_I_RTL_COMP_TAXCODE
{
  key ValuationArea,
      CompanyCode,
      VATRegistration,
      Description
}
