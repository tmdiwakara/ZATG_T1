/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_CE_RTR_CUST_STMNT------------------------------*
*CDS Description : Customer Correspondence Form Input--------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Zuber Khan (TM6533) 20250408--------DS4K901387--------------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@EndUserText.label: 'Form Input'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_RTR_CUST_STMT_PRINT'
@ObjectModel.semanticKey: [ 'OrderId' ]
@ObjectModel.usageType:{
serviceQuality: #A,
      sizeCategory : #M,
      dataClass: #CUSTOMIZING}

define custom entity Z_CE_RTR_CUST_STMNT
  with parameters
    Correspondence  : event_korr,
    CompanyCode     : bukrs,
    AccountType     : koart,
    OpenItemAccount : konko,
    DocumentNumber  : belnr_d,
    FiscalYear      : gjahr
  //Requestor       : usnam,
  //DateOfRequest   : datum,
  //PaymentAdviceNumber : avsid,
  //SourceCompanyCode   : ausbk,
  //CashJournalNumber   : zdecjnr,
  //WBSElement : zdepspnr
{
  key OrderId    : aufnr;
      FileStream : zdefilestream;
}
