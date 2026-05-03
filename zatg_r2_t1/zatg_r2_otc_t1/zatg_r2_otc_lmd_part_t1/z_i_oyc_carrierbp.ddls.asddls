/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_I_OYC_CARRIERBP-----------------------------------------*
*CDS Description : Carrier BP Code---------------------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Sandaruwan Herath (TM6653)   |  20250819     | DS4K902346 
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@EndUserText.label: 'Carrier BP code'
@AccessControl.authorizationCheck: #CHECK
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}
define view entity Z_I_OYC_CARRIERBP
  as select from zotc_cari_bpcode
  association to parent Z_R_OYC_CARRIERBP_S as _CarrierBpCodeAll on $projection.SingletonID = _CarrierBpCodeAll.SingletonID
{
  key sl_no as SlNo,
  key carrier_code as CarrierCode,
  carrier as Carrier,
  bp_code as BpCode,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.localInstanceLastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  lastchangedat as Lastchangedat,
  1 as SingletonID,
  _CarrierBpCodeAll
  
}
