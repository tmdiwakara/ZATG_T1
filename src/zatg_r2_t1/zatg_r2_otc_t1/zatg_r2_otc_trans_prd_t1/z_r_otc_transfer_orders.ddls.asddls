@EndUserText.label: 'Custom Entity for Flight Data'
@ObjectModel: {
    query: {
        implementedBy: 'ABAP:ZCL_OTC_TRANSFER_ORDER'
    }
}

define root custom entity Z_R_OTC_TRANSFER_ORDERS
{

  key StoreID             : werks_d;
  key ProductTransferID   : abap.char(32);
  key OrderID             : ebeln;
      StorageLocationID     : lgort_d;
      StorageLocationName : lgobe;
      ReasonCode          : bsgru;
      ReasonName          : bezei40;
      ReceivingSiteID     : werks_d;
      ReceivingSiteName   : abap.char(30);
      ReceivingSiteType   : vlfkz;
      ProcessingState     : abap.char(2);
      SubmittingState     : abap.char(2);
      Note                : abap.char(255);
      DueAt               : timestamp;
      ChangedAt           : timestamp;
      OrderDate           : bedat;
      DeliveryID          : vbeln;
      ItemCount           : abap.dec(10,1);
      HandlingUnitCount   : int2;
      ChangeAuthorization : abap.char(1);
      SubmitAuthorization : abap.char(1);
      CancelAuthorization : abap.char(1);
      FollowOnActivity    : abap.char(4);
      
      @ObjectModel.filter.enabled: false
      HandlingUnits: composition[0..*] of Z_I_OTC_TRANSFER_ORDERS_HU;
}
