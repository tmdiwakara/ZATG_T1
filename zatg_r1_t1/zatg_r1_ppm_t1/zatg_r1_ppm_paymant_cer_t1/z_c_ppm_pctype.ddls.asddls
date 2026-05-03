/*-----------------------------------------------------------*
*CDS : Consumption View for Payment Cert Type--------------*
*------------------------------------------------------------*
*CDS Name : Z_C_PPM_PCTYPE ----------------------------------*
*CDS Description :Consumption View for Payment Cert Type---*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Vidura Amarakoon (TM6532)  |  20250601  | DS4K901950--------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@EndUserText.label: 'Projection View for Z_R_PPM_PCTYPE'
@ObjectModel.semanticKey: [ 'PcType' ]
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_C_PPM_PCTYPE
  provider contract transactional_query
  as projection on Z_R_PPM_PCTYPE
{
  key PcType,
  Descr,
  LastChangedAt
  
}
