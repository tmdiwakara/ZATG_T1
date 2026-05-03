/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_CARI_BPCODE-----------------------------------------*
*CDS Description : Wrapper View for Carrier BP Code---------------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Karthik Medisetty (TM6382)         |  20250701     | DS4K902346 
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Wrapper view for Carrier BP Code'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}
define view entity Z_I_OTC_CARI_BPCODE
  as select from zotc_cari_bpcode
{
      key sl_no as SlNo,
      key carrier_code as CarrierCode,
      carrier as Carrier,
      bp_code as BpCode,
      createdby as Createdby,
      createdat as Createdat,
      lastchangedby as Lastchangedby,
      lastchangedat as Lastchangedat
      
}
