/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_I_RTL_COMP_TAXCODE-----------------------------*
*CDS Description : Company Code and its Tax Codes------------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Zuber Khan (TM6533)----20250418--------DS4K901488-----------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/

@AbapCatalog.viewEnhancementCategory: [#NONE] 
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Company Tax Codes'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}

define view entity Z_I_RTL_COMP_TAXCODE as select from I_ValuationArea as Valuation
association [1..1] to I_CompanyCode as Company
on Valuation.CompanyCode = Company.CompanyCode
{
 key Valuation.ValuationArea as ValuationArea,
     Valuation.CompanyCode   as CompanyCode,
     Company.VATRegistration as VATRegistration,
     Company.CompanyCodeName as Description
}
