/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_I_RTR_CUST_PDC_DETAILS-------------------------*
*CDS Description : Customer Correspondence PDC Details-------*
*------------------------------------------------------------*
*Created/Changed by |----Date----|Change#/Transport----------*
*Zuber Khan (TM6533)--20251107--------DS4K901387-------------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/

@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Customer Correspondence PDC Details'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_RTR_CUST_PDC_DETAILS
  as select from Z_I_RTR_CUSTOMER_STMT as CustomerStmt
    inner join   I_BillOfExchange      as DocSegment on(
      DocSegment.CompanyCode                = CustomerStmt.CompanyCode
      and DocSegment.FiscalYear             = CustomerStmt.FiscalYear
      and DocSegment.AccountingDocument     = CustomerStmt.DocumentNumber
      and DocSegment.AccountingDocumentItem = CustomerStmt.DocumentItem
    )
{
  key CustomerStmt.CompanyCode,
  key CustomerStmt.FiscalYear,
  key CustomerStmt.DocumentNumber,
  key CustomerStmt.DocumentItem,
  key CustomerStmt.AccountNumber,
      DocSegment.Cheque,
      CustomerStmt.Currency,
      @Semantics: { amount : {currencyCode: 'Currency'} }
      CustomerStmt.AbsoluteAmountInCoCodeCrcy,
      CustomerStmt.DueCalculationBaseDate
}
where
      CustomerStmt.SpecialGLCode            = 'W'
  and CustomerStmt.SpecialGLTransactionType = 'W'
