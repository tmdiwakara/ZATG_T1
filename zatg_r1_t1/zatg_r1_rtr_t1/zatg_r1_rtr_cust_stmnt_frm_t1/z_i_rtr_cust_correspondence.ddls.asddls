/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_I_RTR_CUST_CORRESPONDENCE----------------------*
*CDS Description : Customer Correspondence Request-----------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Zuber Khan (TM6533) 20250408--------DS4K901387--------------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Customer Correspondence Request'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}

define view entity Z_I_RTR_CUST_CORRESPONDENCE
  as select distinct from Z_I_RTR_CUSTOMER_STMT      as CustomerStmt
    cross join            I_CorrespondenceType       as Correspond

  //Start of Addition for IST3 Defect#3-13325 on 11/25/2025 by Zuber Khan
    left outer join       Z_I_RTR_CUST_PROFIT_CENTER as CustProfit on(
      CustProfit.AccountingDocument         = CustomerStmt.DocumentNumber
      and CustProfit.AccountingDocumentItem = CustomerStmt.DocumentItem
      and CustProfit.CompanyCode            = CustomerStmt.CompanyCode
      and CustProfit.FiscalYear             = CustomerStmt.FiscalYear
    )
  //End of Addition for IST3 Defect#3-13325 on 11/25/2025 by Zuber Khan

{
  key CustomerStmt.CompanyCode,
  key CustomerStmt.AccountNumber,
      Correspond.Correspondence,
      CustomerStmt.FiscalYear,
      CustomerStmt.DocumentNumber,
      CustomerStmt.DocumentItem, //Added for IST3 Defect#3-12744 on 10/03/2025 by Zuber Khan
      CustomerStmt.AccountType,
      CustomerStmt.AccountingDocumentType,
      CustomerStmt.PostingDate,
      CustomerStmt.DocumentDate,
      //CustomerStmt.ProfitCenter,
      CustProfit.ProfitCenter,
      CustomerStmt.DueDate,
      CustomerStmt.PurchasingDocument,
      CustomerStmt.Currency,
      @Semantics: { amount : {currencyCode: 'Currency'} }
      CustomerStmt.Functional_Amount,
      @Semantics: { amount : {currencyCode: 'Currency'} }
      CustomerStmt.Transaction_Amount,
      CustomerStmt.CustomerName,
      CustomerStmt.CompanyName,
      CustomerStmt.BillingDocument,
      CustomerStmt.Contract,
      CustomerStmt.ContractDescription,
      CustomerStmt.Remarks
}
