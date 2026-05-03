@EndUserText.label: 'Ounass Attachments request structure'
define abstract entity Z_A_PTP_LUXOTTICAMSGOUT 
{
     
//  key   SapPo          : vdm_purchaseorder;  
//  key   SapItem        : posnr;
  Type           : bapi_mtype;
  Id             : symsgid;
  MsgNo          : symsgno;
  Message        : abap.string( 1024  );  
      
  //_MSG : association to parent Z_A_PTP_LuxotticaFileOut ;
}
