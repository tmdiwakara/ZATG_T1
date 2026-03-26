/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_R_PTP_PROD_REG  -------------------------------------------*
*CDS Description : Product Registration - Root View ---------------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*A.A. Vidura                        |  20251016     | DS4K905788        --*
*Description : RAP Root View for Product Registration Display & Upload --*
*------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ObjectModel.usageType:{
  serviceQuality: #B,
  sizeCategory: #M,
  dataClass: #TRANSACTIONAL
}
@EndUserText.label: 'Product Registration Root'
define root view entity Z_R_PTP_PROD_REG
  as select from zprodreg
{
  key material                     as Material,

      @EndUserText.label: 'Kuwait MOH Status'
      mmsta_kwt_moh                as RegStatusKuwait_MOH,

      @EndUserText.label: 'Kuwait PAI Status'
      mmsta_kwt_pai                as RegStatusKuwait_PAI,

      @EndUserText.label: 'Bahrain MOH Status'
      mmsta_bhr_moh                as RegStatusBahrain_MOH,

      @EndUserText.label: 'Oman MQC Status'
      mmsta_omn_mqc                as RegStatusOman_MQC,

      @EndUserText.label: 'UAE DM Status'
      mmsta_uae_dm                 as RegStatusUAE_DM,

      @EndUserText.label: 'UAE MOIAT Status'
      mmsta_uae_moiat              as RegStatusUAE_MOIAT,

      @EndUserText.label: 'KSA SABER Status'
      mmsta_ksa_saber              as RegStatusKSA_SABER,

      @EndUserText.label: 'KSA GSO Status'
      mmsta_ksa_gso                as RegStatusKSA_GSO,

      @EndUserText.label: 'KSA SFDA Status'
      mmsta_ksa_sfda               as RegStatusKSA_SFDA,

      @EndUserText.label: 'Qatar QOS Status'
      mmsta_qa_qos                 as RegStatusQatar_QOS,

      @EndUserText.label: 'Created By'
      created_by                   as CreatedBy,

      @EndUserText.label: 'Created On'
      created_at                   as CreatedAt,

      @EndUserText.label: 'Changed By'
      last_changed_by              as LastChangedBy,

      @EndUserText.label: 'Changed On'
      last_changed_at              as LastChangedAt
}
