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
@EndUserText.label: 'Custom Item Data'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #L,
    dataClass: #MIXED
}
define view entity Z_I_EWM_CUST_ITEM_DATA
  as select from zewm_custom_item
  association to parent Z_R_EWM_CUST_HEADER_DATA as _custHead on $projection.Lgnum = _custHead.Lgnum
                                                              and $projection.CustRefno = _custHead.CustRefno
                                                              and $projection.CustReftyp = _custHead.CustReftyp
                                                              and $projection.DpInd = _custHead.DpInd
                                                              and $projection.Prod = _custHead.Prod
                                                              and $projection.Ped = _custHead.Ped   
                                                              and $projection.ParentGuid = _custHead.ParentGuid         
{
  key lgnum       as Lgnum,
  key cust_refno  as CustRefno,
  key cust_reftyp as CustReftyp,
  key dp_ind      as DpInd,
  key prod        as Prod,
  key ped         as Ped,
  key parent_guid as ParentGuid,
  key itm_seqno   as ItmSeqno,
      delv_num    as DelvNum,
      item_num    as ItemNum,
      refdoc      as Refdoc,
      trn_typ     as TrnTyp,
      changedat   as Changedat,
      @Semantics.quantity.unitOfMeasure : 'Buom'
      qty         as Qty,
      buom        as Buom,
      tu          as Tu,
      createdby   as Createdby,
      changedby   as Changedby,
      _custHead
}
