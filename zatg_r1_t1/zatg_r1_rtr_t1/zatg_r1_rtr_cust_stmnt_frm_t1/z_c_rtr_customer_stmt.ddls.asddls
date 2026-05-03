/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_C_RTR_CUSTOMER_STMT----------------------------*
*CDS Description : Customer Statement Projection View--------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Zuber Khan (TM6533) 20250408--------DS4K901387--------------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Customer Statement Projection View'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true

define root view entity Z_C_RTR_CUSTOMER_STMT
  provider contract transactional_query
  as projection on Z_R_RTR_CUSTOMER_STMT
{

  key CompanyCode,
  key FiscalYear,
  key DocumentNumber,
  key DocumentItem, //Added for IST3 Defect#3-12744 on 10/03/2025 by Zuber Khan
      AccountNumber,
      AccountType,
      PostingDate,
      DocumentDate,
      //ProfitCenter,
      DueDate,
      PurchasingDocument,
      Currency,
      @Semantics: { amount : {currencyCode: 'Currency'} }
      Functional_Amount,
      @Semantics: { amount : {currencyCode: 'Currency'} }
      Transaction_Amount,
      CustomerName,
      CompanyName,
      BillingDocument,
      Contract,
      ContractDescription,
      Remarks
}
