@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Custom Item Data - Consumption'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_C_EWM_CUST_ITEM_DATA
  as projection on Z_I_EWM_CUST_ITEM_DATA
{
  key Lgnum,
  key CustRefno,
  key CustReftyp,
  key DpInd,
  key Prod,
  key Ped,
  key ParentGuid,
  key ItmSeqno,
      DelvNum,
      ItemNum,
      Refdoc,
      TrnTyp,
      Changedat,
      @Semantics.quantity.unitOfMeasure : 'Buom'
      Qty,
      Buom,
      Tu,
      Createdby,
      Changedby,
      /* Associations */
     _custHead : redirected to parent Z_C_EWM_CUST_HEADER_DATA
}
