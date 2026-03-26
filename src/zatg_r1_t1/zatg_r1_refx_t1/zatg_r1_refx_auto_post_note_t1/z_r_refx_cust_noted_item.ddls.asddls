@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Customer Noted Item'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_R_REFX_CUST_NOTED_ITEM 
    as select from Z_I_REFX_CUST_NOTED_ITEM
{
    key CompanyCode,
    key AccountNumber,
    key DocumentNumber,
    key FiscalYear,
    key SplGLIndicator,
    key Item,
        PostingDate,
        DueDate,
        Currency,
        @Semantics.amount.currencyCode: 'Currency'
        Amount,
        Assignment,
        Header_Text,
        Header_Reference  
}
