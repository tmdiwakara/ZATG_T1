@EndUserText.label: 'Send Comission Invoice'
//@ObjectModel.query.implementedBy: 'ABAP:ZCL_PTP_COMISSION_INVOICE'
@ObjectModel.semanticKey: [ 'OrderId' ]
@ObjectModel.usageType:{
serviceQuality: #A,
      sizeCategory : #M,
      dataClass: #CUSTOMIZING}

define custom entity Z_CE_PTP_COMIS_INV
  with parameters
    Correspondence  : event_korr,
    CompanyCode     : bukrs,
    AccountType     : koart,
    OpenItemAccount : konko,
    DocumentNumber  : belnr_d,
    DocumentItem    : buzei,
    FiscalYear      : gjahr
{
  key OrderId    : aufnr;
      FileStream : zdefilestream;
}
