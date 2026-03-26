@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Custom Header Data - Consumption'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType: {
  serviceQuality: #C,    
  sizeCategory:  #XL,     
  dataClass:     #TRANSACTIONAL  
}
define root view entity Z_C_EWM_CUST_HEADER_DATA
  provider contract transactional_query
  as projection on Z_R_EWM_CUST_HEADER_DATA
{
  key Lgnum,
  key CustRefno,
  key CustReftyp,
  key DpInd,
  key Prod,
  key Ped,
  key ParentGuid,
      DelvNum,
      Status,
      Createdat,
      Changedat,
      @Semantics.quantity.unitOfMeasure : 'Buom'
      PlanQty,
      @Semantics.quantity.unitOfMeasure : 'Buom'
      RecvQty,
      @Semantics.quantity.unitOfMeasure : 'Buom'
      ShipQty,
      @Semantics.quantity.unitOfMeasure : 'Buom'
      AdjQty,
      @Semantics.quantity.unitOfMeasure : 'Buom'
      AvailQty,
      Buom,
      Createdby,
      Changedby,
      _custItem : redirected to composition child Z_C_EWM_CUST_ITEM_DATA
}
