@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Customs Heasder Data - Root'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType: {
  serviceQuality: #C,    
  sizeCategory:  #XL,     
  dataClass:     #TRANSACTIONAL  
}
define root view entity Z_R_EWM_CUST_HEADER_DATA
  as select from Z_I_EWM_CUST_HEADER_DATA
  //composition of target_data_source_name as _association_name
  composition [0..*] of Z_I_EWM_CUST_ITEM_DATA as _custItem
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
      _custItem // Make association public
}
