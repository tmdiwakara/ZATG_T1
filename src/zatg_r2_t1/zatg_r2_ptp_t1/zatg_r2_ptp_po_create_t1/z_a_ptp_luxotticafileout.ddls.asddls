@EndUserText.label: 'Luxottica File Output Strcture'
define root abstract entity Z_A_PTP_LuxotticaFileOut
{
  TranType       : abap.char( 3 );
  CustomerCode   : abap.char( 8 );
  CustomerName   : abap.char( 30 );
  DocumentNumber : abap.numc( 10 );
  DocumentDate   : abap.char( 8 );
  Quantity       : abap.numc( 7 );
  LocationType   : abap.char( 1 );
  StoreCode      : abap.char( 10 );
  SkuStatusCode  : abap.char( 2 );
  UpcEan         : abap.char(18);
  LuxoticcaSku   : abap.char( 9 );
  Uom            : abap.char( 2 );
  SkuDescription : abap.char( 30 );
  SapItem        : posnr;
  SapSupplier    : lifnr;
  SapLoc         : lgort_d;
  SapLocType     : /sapapo/c_loctype;
  SapPo          : vdm_purchaseorder;
  ProcessInd     : abap.char( 1 );
  FileName       : abap.char( 100 );
//  ErrorType      : abap.char( 2 );
//  ErrorDesc      : abap.char( 2 );

//  MSG : composition[0..*] of Z_A_PTP_LUXOTTICAMSGOUT;
  
  Type           : bapi_mtype;
  Id             : symsgid;
  MsgNo          : symsgno;
  Message        : abap.string( 1024  );
  //ZPTPPOMESSAGE_T ; 
//  "bapi_msg;

  


}
