/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_C_OYC_CARRIERBP-----------------------------------------*
*CDS Description : Maintain Carrier BP Code---------------------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Sandaruwan Herath (TM6653)   |  20250819     | DS4K902346 
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@EndUserText.label: 'Maintain Carrier BP code'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}
define view entity Z_C_OYC_CARRIERBP
  as projection on Z_I_OYC_CARRIERBP
{
  key SlNo,
  key CarrierCode,
  Carrier,
  BpCode,
  Createdby,
  Createdat,
  @Consumption.hidden: true
  Lastchangedby,
  @Consumption.hidden: true
  Lastchangedat,
  @Consumption.hidden: true
  SingletonID,
  _CarrierBpCodeAll : redirected to parent Z_C_OYC_CARRIERBP_S
  
}
