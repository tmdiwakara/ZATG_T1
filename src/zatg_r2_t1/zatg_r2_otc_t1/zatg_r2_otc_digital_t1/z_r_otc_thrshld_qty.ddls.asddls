/*-----------------------------------------------------------*
*------------------CDS-View Change Tracking------------------*
*------------------------------------------------------------*
*CDS Name : Z_R_OTC_THRSHLD_QTY                              *
*CDS Description : Root view for threshold Qty               *
*------------------------------------------------------------*
*Created/Changed by        |  Date      |Change#/Transport   *
*Rishabh Agarwal (TM6751)  |  20250616  | DS4K902128         *
*Description : Initial Development                           *
*------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root view for threshold qty'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType: {
    serviceQuality: #A,
    sizeCategory: #XXL,
    dataClass: #TRANSACTIONAL
}
define root view entity Z_R_OTC_THRSHLD_QTY
  as select from 
  zotc_thrshld_qty
{
  key cast( article as abap.char(18) )           as Article,
  key site               as Site,
      marketplace_vendor as MarketplaceVendor,
      threshold_qty      as ThresholdQty,
       @Semantics.user.lastChangedBy: true
      lastchangedby      as Lastchangedby,
      @Semantics.systemDateTime.lastChangedAt: true
      lastchangedon      as Lastchangedon
}
