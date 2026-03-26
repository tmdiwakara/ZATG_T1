/*-----------------------------------------------------------*
*------------------CDS-View Change Tracking------------------*
*------------------------------------------------------------*
*CDS Name : Z_C_OTC_THRSHLD_QTY                              *
*CDS Description : Consumption view for threshold Qty        *
*------------------------------------------------------------*
*Created/Changed by        |  Date      |Change#/Transport   *
*Rishabh Agarwal (TM6751)  |  20250616  | DS4K902128         *
*Description : Initial Development                           *
*------------------------------------------------------------*/

@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view for threshold Qty'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType: {
    serviceQuality: #A,
    sizeCategory: #XXL,
    dataClass: #TRANSACTIONAL
}
@Metadata.allowExtensions: true

define root view entity Z_C_OTC_THRSHLD_QTY
  provider contract transactional_query
  as projection on Z_R_OTC_THRSHLD_QTY
{
  key Article,
  key Site,
      MarketplaceVendor,
      ThresholdQty,
      Lastchangedby,
      Lastchangedon
}
