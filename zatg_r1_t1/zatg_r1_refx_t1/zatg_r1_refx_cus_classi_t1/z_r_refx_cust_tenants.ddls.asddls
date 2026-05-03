@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root view for input Customer Tenants'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}
define root view entity Z_R_REFX_CUST_TENANTS
  as select from I_JournalEntryItem as JournalItem
{
  key SourceLedger,
  key CompanyCode,
  key FiscalYear,
  key AccountingDocument,
  key Ledger,
      FinancialAccountType,
      Customer,
      CompanyCode                     as customer_comapnycode,
      cast(' ' as abap.char( 1000 ) ) as longtext,
      cast(' ' as abap.char( 1000 ) ) as cust_longtext
}
