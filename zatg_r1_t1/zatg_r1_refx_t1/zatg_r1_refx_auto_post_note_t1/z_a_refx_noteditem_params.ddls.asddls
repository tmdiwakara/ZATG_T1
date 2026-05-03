@EndUserText.label: 'Customer Noted Item Params'
define abstract entity z_a_refx_noteditem_params
{
    CompanyCode     : bukrs;
    AccountNumber   : kunnr;
    DocumentNumber  : belnr_d;
    FiscalYear      : gjahr;
    DueDate         : datum; 
    Assignment      : dzuonr;
    Item            : buzei;
    
    Form: association to parent z_a_refx_noteditem_formin;    
}
