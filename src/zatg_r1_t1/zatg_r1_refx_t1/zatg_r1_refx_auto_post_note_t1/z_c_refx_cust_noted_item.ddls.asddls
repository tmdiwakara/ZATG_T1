@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Customer Noted Item'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true

define root view entity Z_C_REFX_CUST_NOTED_ITEM 
    provider contract transactional_query
    as projection on  Z_R_REFX_CUST_NOTED_ITEM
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
