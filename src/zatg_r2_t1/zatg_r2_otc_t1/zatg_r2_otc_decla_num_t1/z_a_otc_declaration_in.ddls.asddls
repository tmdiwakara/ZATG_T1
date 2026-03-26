@EndUserText.label: 'Abstract view for Declaration Update'
define root abstract entity Z_A_OTC_DECLARATION_IN
  
{

key DeliveryDocument : abap.char(10);
PartnerCode : abap.char( 20 );
EcomOrgCode : abap.char( 20 );
CipherMessageId : abap.char(120);
InvoiceNumber   : abap.char(10);
ResponseType    : abap.char(1);
DeclarationNo   : abap.char(40);
RequestNo       : abap.char(20);
DecVerNo        : abap.char(2);
DeclarationStatus : abap.char(2);
DeclarationStatusDat: abap.dats(8);
TransactionType : abap.char(2);
EcomOrderNo     : abap.char(35);  //Added by TM6701 on 17.11.2025

}
