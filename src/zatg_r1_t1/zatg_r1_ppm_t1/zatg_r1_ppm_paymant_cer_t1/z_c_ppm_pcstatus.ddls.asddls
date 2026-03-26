/*-----------------------------------------------------------*
*CDS : Consumption View for Payment Cert Status--------------*
*------------------------------------------------------------*
*CDS Name : Z_C_PPM_PCSTATUS --------------------------------*
*CDS Description :Consumption View for Payment Cert Status---*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Vidura Amarakoon (TM6532)  |  20250601  | DS4K901950--------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@EndUserText.label: 'Projection View for Z_R_PPM_PCSTATUS'
@ObjectModel.semanticKey: [ 'PcStatus' ]
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_C_PPM_PCSTATUS
  provider contract transactional_query
  as projection on Z_R_PPM_PCSTATUS
{
  key PcStatus,
  Descr,
  LastChangedAt
  
}
