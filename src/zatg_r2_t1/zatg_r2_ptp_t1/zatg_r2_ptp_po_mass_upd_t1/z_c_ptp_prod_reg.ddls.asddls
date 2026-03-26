/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_C_PTP_PROD_REG  -------------------------------------------*
*CDS Description : Product Registration - Consumption Projection --------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*A.A. Vidura                        |  20251016     | DS4K905788        --*
*Description : RAP Consumption Projection for Fiori  --------------------*
*------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ObjectModel.usageType:{
  serviceQuality: #B,
  sizeCategory: #S,
  dataClass: #TRANSACTIONAL
}
@EndUserText.label: 'Product Registration Consumption'
@Metadata.allowExtensions: true

define root view entity Z_C_PTP_PROD_REG
  provider contract transactional_query
  as projection on Z_R_PTP_PROD_REG
{
  key Material,

      @EndUserText.label: 'Kuwait MOH'
      RegStatusKuwait_MOH,

      @EndUserText.label: 'Kuwait PAI'
      RegStatusKuwait_PAI,

      @EndUserText.label: 'Bahrain MOH'
      RegStatusBahrain_MOH,

      @EndUserText.label: 'Oman MQC'
      RegStatusOman_MQC,

      @EndUserText.label: 'UAE DM'
      RegStatusUAE_DM,

      @EndUserText.label: 'UAE MOIAT'
      RegStatusUAE_MOIAT,

      @EndUserText.label: 'KSA SABER'
      RegStatusKSA_SABER,

      @EndUserText.label: 'KSA GSO'
      RegStatusKSA_GSO,

      @EndUserText.label: 'KSA SFDA'
      RegStatusKSA_SFDA,

      @EndUserText.label: 'Qatar QOS'
      RegStatusQatar_QOS,

      CreatedBy,
      CreatedAt,
      LastChangedBy,
      LastChangedAt
}
