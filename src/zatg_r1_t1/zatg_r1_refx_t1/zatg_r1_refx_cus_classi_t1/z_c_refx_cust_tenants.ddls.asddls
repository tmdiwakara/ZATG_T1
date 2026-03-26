@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for customer'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}
define root view entity Z_C_REFX_CUST_TENANTS
  provider contract transactional_query
  as projection on Z_R_REFX_CUST_TENANTS
{
    key SourceLedger,
    key CompanyCode,
    key FiscalYear,
    key AccountingDocument,
    key Ledger,
    FinancialAccountType,
    Customer,
    customer_comapnycode,
    longtext,
    cust_longtext
}
