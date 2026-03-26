@EndUserText.label: 'Luxottica PO Line Structure'
define abstract entity Z_A_PTP_LuxotticaPOLine
{
    key   DocumentNumber : abap.numc( 10 );
//          PONum: abap.char( 10 ) ;    
          TranType       : abap.char( 3 );
          CustomerCode   : abap.char( 8 );
          CustomerName   : abap.char( 30 );        
          DocumentDate   : abap.char( 8 );
          Quantity       : abap.numc( 7 );
          LocationType   : abap.char( 1 );
          StoreCode      : abap.char( 10 );
          SkuStatusCode  : abap.char( 2 );
          UpcEan         : abap.char(18);
          LuxoticcaSku   : abap.char( 9 );
          Uom            : abap.char( 2 );
          SkuDescription : abap.char( 30 );
          SapItem        : ebelp;
          //SapSupplier    : lifnr;
          //SapLoc        : lgort_d;
          //SapLocType     : /sapapo/c_loctype;
          //SapPo          : vdm_purchaseorder;
          //ProcessInd     : abap.char( 1 );
          FileName       : abap.char( 100 );
       
    _LuxotticaFile: association to parent Z_A_PTP_LuxotticaFileIn;

}
