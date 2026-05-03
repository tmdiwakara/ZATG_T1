@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Customer Noted Items'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_REFX_CUST_NOTED_ITEM 
    as select from Z_I_REFX_NOTED_ITEM as NotedItem
        inner join Z_I_CA_PARAMETER as Param on(
        Param.PropertyVal1 = NotedItem. SplGLIndicator
    )
{
    key NotedItem.CompanyCode,
    key NotedItem.AccountNumber,
    key NotedItem.DocumentNumber,
    key NotedItem.FiscalYear,
    key NotedItem.SplGLIndicator,
    key NotedItem.Item,
        NotedItem.PostingDate,
        NotedItem.DueDate,
        NotedItem.Currency,
        @Semantics.amount.currencyCode: 'Currency'
        NotedItem.Amount,
        NotedItem.Assignment,
        NotedItem.Header_Text,
        NotedItem.Header_Reference
            
}
where
        Param.RicefID    = 'REFX-RE-E0012'
    and Param.ActionCode = 'VALIDATION'    
    and Param.PropName1  = 'SPECIAL_GL_INDICATOR'
