/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_I_MDA_PROD_REG_INFO  --------------------------------------*
*CDS Description :Product Registration Relevant Information  ------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Thushara Samaradiwakara (TM6389)   |  20250528     | DS4K901770       --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Prod. Registration Relevant Information'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #C,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_MDA_PROD_REG_INFO
  as select from zprodreg
{
  key material                     as Material,
      vpn                          as VPN,
      @EndUserText.label: 'Import Code'
      import_code                  as ImportCode,

      stawn_exp_ksa                as HSExportCodeforKSA,
      mmsta_ksa_saber              as KSARegistrationStatusSABERSA,
      certnum_ksa_saber            as KSACertificateNumberSABERSASO,
      validity_ksa_saber           as KSASpecificValiditySABERSASO,
      ksa_alert_saber              as KSAAlertSABER,
      mmsta_ksa_gso                as KSARegistrationStatusGSO,
      certnum_ksa_gso              as KSACertificateNumberGSO,
      validity_ksa_gso             as KSASpecificValidityGSO,
      ksa_alert_gso                as KSAAlertGSO,
      mmsta_ksa_sfda               as KSARegistrationStatusSFDA,
      certnum_ksa_sfda             as KSACertificateNumberSFDA,
      validity_ksa_sfda            as KSASpecificValiditySFDA,
      ksa_alert_sfda               as KSAAlertSFDA,

      stawn_exp_kwt                as HSExportCodeforKuwait,
      mmsta_kwt_moh                as KuwaitMOHRegistrationStatus,
      certnum_kwt_moh              as KuwaitCertificateNumberMOH,
      validity_kwt_moh             as KuwaitSpecificValidityMOH,
      kuwait_alert_moh             as KuwaitAlertMOH,
      mmsta_kwt_pai                as KuwaitPAIRegistrationStatus,
      certnum_kwt_pai              as KuwaitCertificateNumberPAI,
      validity_kwt_pai             as KuwaitSpecificValidityPAI,
      kuwait_alert_pai             as KuwaitAlertPAI,

      stawn_exp_bhr                as HSExportCodeforBahrain,
      mmsta_bhr_moh                as BahrainMOHRegistrationStatus,
      certnum_bhr_moh              as BahrainCertificateNumberMOH,
      validity_bhr_moh             as BahrainSpecificValidityMOH,
      bahrain_alert_moh            as BahrainAlertMOH,

      mmsta_qa_qos                 as QatarQOSRegistrationStatus,
      stawn_exp_qa                 as HSExportCodeforQatar,
      certnum_qa_qos               as QatarCertificateNumberQOS,
      validity_qa_qos              as QatarSpecificValidityQOS,
      qatar_alert_qas              as QatarAlertQAS,

      mmsta_omn_mqc                as OmanMQCRegistrationStatus,
      stawn_exp_omn                as HSExportCodeforOman,
      certnum_omn_mqc              as OmanCertificateNumberMQC,
      validity_omn_mqc             as OmanSpecificValidityMQC,
      oman_alert_mqc               as OmanAlertMQC,

      mmsta_uae_dm                 as UAEDMRegistrationStatus,
      stawn_exp_uae_dm             as HSExportCodeforUAEDM,
      certnum_uae_dm               as UAECertificateNumberDM,
      validity_uae_dm              as UAESpecificValidityDM,
      uae_alert_dm                 as UAEAlertDM,

      mmsta_uae_moiat              as UAEMoIATRegistrationStatus,
      stawn_exp_uae_moiat          as HSExportCodeforUAEMoIAT,
      certnum_uae_moiat            as UAECertificateNumberMoIAT,
      validity_uae_moiat           as UAESpecificValidityMoIAT,
      uae_alert_moiat              as UAEAlertMoIAT,

      pc_number                    as PCNumber,
      pc_start_date                as PCStartDate,
      pc_end_date                  as PCEndDate,
      notifying_body               as NotifyingBody,
      test_report_number           as TestReportNumber,
      test_report_start_date       as TestReportStartDate,
      test_report_end_date         as TestReportEndDate,
      testing_body                 as TestingBody,
      record_status                as RecordStatus,

      //Error Infomation
      material_error               as Material_E,
      validity_ksa_saber_error     as KSASpecificValiditySABERSASO_E,
      validity_ksa_gso_error       as KSASpecificValidityGSO_E,
      validity_ksa_sfda_error      as KSASpecificValiditySFDA_E,
      validity_kwt_moh_error       as KuwaitSpecificValidityMOH_E,
      validity_kwt_pai_error       as KuwaitSpecificValidityPAI_E,
      validity_bhr_moh_error       as BahrainSpecificValidityMOH_E,
      validity_qa_qos_error        as QatarSpecificValidityQOS_E,
      validity_omn_mqc_error       as OmanSpecificValidityMQC_E,
      validity_uae_dm_error        as UAESpecificValidityDM_E,
      validity_uae_moiat_error     as UAESpecificValidityMoIAT_E,

      pc_start_date_error          as PCStartDate_E,
      pc_end_date_error            as PCEndDate_E,
      test_report_start_date_error as TestReportStartDate_E,
      test_report_end_date_error   as TestReportEndDate_E,

      mmsta_ksa_saber_error        as KSARegistrationStatusSABERSA_E,
      mmsta_ksa_gso_error          as KSARegistrationStatusGSO_E,
      mmsta_ksa_sfda_error         as KSARegistrationStatusSFDA_E,
      mmsta_kwt_moh_error          as KuwaitMOHRegistrationStatus_E,
      mmsta_kwt_pai_error          as KuwaitPAIRegistrationStatus_E,
      mmsta_bhr_moh_error          as BahrainMOHRegistrationStatus_E,
      mmsta_qa_qos_error           as QatarQOSRegistrationStatus_E,
      mmsta_omn_mqc_error          as OmanMQCRegistrationStatus_E,
      mmsta_uae_dm_error           as UAEDMRegistrationStatus_E,
      mmsta_uae_moiat_error        as UAEMoIATRegistrationStatus_E,

      @Semantics.user.createdBy: true
      created_by                   as CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      created_at                   as CreatedAt,
      @Semantics.user.lastChangedBy: true
      last_changed_by              as LastChangedBy,
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at              as LastChangedAt

}
