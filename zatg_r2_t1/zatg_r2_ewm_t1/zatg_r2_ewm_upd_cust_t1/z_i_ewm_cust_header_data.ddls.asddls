//*&---------------------------------------------------------------------*
//*& Title        :  Custom Item data
//*& Item Ref     :  RICEF ATG_EWM_E0005
//*& Date         :  19/07/2025
//*& Author       :  Jayasri Suresh /TM6529
//*&---------------------------------------------------------------------*
//*& M O D I F I C A T I O N   L O G                                     *
//*&---------------------------------------------------------------------*
//*& Date         Programmer    Request #   Description                  *
//*&---------------------------------------------------------------------*
//*& mm/dd/yyyy   Xxxxxxxxxx    XXXXXXXXX   XXXX XXXXXXX*
//*&---------------------------------------------------------------------*
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Customs Heasder Data'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #L,
    dataClass: #MIXED
}
define view entity Z_I_EWM_CUST_HEADER_DATA
  as select from zewm_custom_head
{
  key lgnum       as Lgnum,
  key cust_refno  as CustRefno,
  key cust_reftyp as CustReftyp,
  key dp_ind      as DpInd,
  key prod        as Prod,
  key ped         as Ped,
  key parent_guid as ParentGuid,
      delv_num    as DelvNum,
      status      as Status,
      createdat   as Createdat,
      changedat   as Changedat,
      @Semantics.quantity.unitOfMeasure : 'Buom'
      plan_qty    as PlanQty,
      @Semantics.quantity.unitOfMeasure : 'Buom'
      recv_qty    as RecvQty,
      @Semantics.quantity.unitOfMeasure : 'Buom'
      ship_qty    as ShipQty,
      @Semantics.quantity.unitOfMeasure : 'Buom'
      adj_qty     as AdjQty,
      @Semantics.quantity.unitOfMeasure : 'Buom'
      avail_qty   as AvailQty,
      buom        as Buom,
      createdby   as Createdby,
      changedby   as Changedby
}
