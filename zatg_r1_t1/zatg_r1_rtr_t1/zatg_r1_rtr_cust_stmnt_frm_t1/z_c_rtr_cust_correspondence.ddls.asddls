/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_C_RTR_CUST_CORRESPONDENCE----------------------*
*CDS Description : Customer Correspondence Proj RootView-----*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Zuber Khan (TM6533) 20250408--------DS4K901387--------------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Customer Correspondence Proj RootView'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true

define root view entity Z_C_RTR_CUST_CORRESPONDENCE
  provider contract transactional_query
  as projection on Z_R_RTR_CUST_CORRESPONDENCE
{
  key CompanyCode,
  key AccountType,
  key AccountNumber,
  key DocumentNumber,
  key DocumentItem, //Added for IST3 Defect#3-12744 on 10/03/2025 by Zuber Khan
  key Correspondence,
      FiscalYear,
      Currency,
      @Semantics: { amount : {currencyCode: 'Currency'} }
      Transaction_Amount,
      PostingDate,  //Added for PTP-OB-I0005 on 10/18/2025 by Zuber Khan
      Contract
}
