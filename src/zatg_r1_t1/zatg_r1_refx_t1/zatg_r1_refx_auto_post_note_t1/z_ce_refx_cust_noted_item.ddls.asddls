@EndUserText.label: 'Custom Entity - Customer Noted Item'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_REFX_CUSTOMER_NOTED_ITEMS'
@ObjectModel.semanticKey: [ 'OrderId' ]
@ObjectModel.usageType:{
serviceQuality: #A,
      sizeCategory : #M,
      dataClass: #CUSTOMIZING}

define custom entity Z_CE_REFX_CUST_NOTED_ITEM
    with parameters
    CompanyCode     : bukrs,
    AccountNumber   : kunnr,
    DocumentNumber  : belnr_d,
    FiscalYear      : gjahr,
    DueDate         : datum,
    Assignment      : dzuonr
{
key OrderId    : aufnr;
    FileStream : zdefilestream;
}
