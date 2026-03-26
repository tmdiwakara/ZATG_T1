@EndUserText.label: 'Return Delivery Create'
define abstract entity Z_A_RETURNDELIVERYCREATE
{
//   CustomerReturnDelivery : vbeln_vl;
   
   DeliveryDocumentType   : lfart;
   
   SDDocumentCategory     : vbtypl;
   
   DeliveryBlockChain     : abap.char(1);
    
}
