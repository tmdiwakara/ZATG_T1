/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_C_MDA_PROD_REG   ------------------------------------------*
*CDS Description :Manage Product Registration Consumption View   --------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Thushara Samaradiwakara (TM6389)   |  20250528     | DS4K901770       --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Manage Product Registration'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #C,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_C_MDA_PROD_REG
  provider contract transactional_query
  as projection on Z_R_MDA_PROD_REG
{
  key Material,
      Brand,
      VPN,
      Barcode,
      ProductName,
      CountryOfOrigin,
      CountryOfOriginVH,
      @EndUserText.label: 'Import Code'
      ImportCode,

      HSExportCodeforKSA,
      KSARegistrationStatusSABERSA,
      KSACertificateNumberSABERSASO,
      KSASpecificValiditySABERSASO,
      KSAAlertSABER,

      KSACertificateNumberGSO,
      KSARegistrationStatusGSO,
      KSASpecificValidityGSO,
      KSAAlertGSO,

      KSARegistrationStatusSFDA,
      KSACertificateNumberSFDA,
      KSASpecificValiditySFDA,
      KSAAlertSFDA,

      HSExportCodeforKuwait,
      KuwaitMOHRegistrationStatus,
      KuwaitCertificateNumberMOH,
      KuwaitSpecificValidityMOH,
      KuwaitAlertMOH,

      KuwaitPAIRegistrationStatus,
      KuwaitCertificateNumberPAI,
      KuwaitSpecificValidityPAI,
      KuwaitAlertPAI,

      HSExportCodeforBahrain,
      BahrainMOHRegistrationStatus,
      BahrainCertificateNumberMOH,
      BahrainSpecificValidityMOH,
      BahrainAlertMOH,

      HSExportCodeforQatar,
      QatarQOSRegistrationStatus,
      QatarCertificateNumberQOS,
      QatarSpecificValidityQOS,
      QatarAlertQAS,

      HSExportCodeforOman,
      OmanMQCRegistrationStatus,
      OmanCertificateNumberMQC,
      OmanSpecificValidityMQC,
      OmanAlertMQC,

      HSExportCodeforUAEDM,
      UAEDMRegistrationStatus,
      UAECertificateNumberDM,
      UAESpecificValidityDM,
      UAEAlertDM,

      HSExportCodeforUAEMoIAT,
      UAEMoIATRegistrationStatus,
      UAECertificateNumberMoIAT,
      UAESpecificValidityMoIAT,
      UAEAlertMoIAT,

      PCNumber,
      PCStartDate,
      PCEndDate,
      NotifyingBody,
      TestReportNumber,
      TestReportStartDate,
      TestReportEndDate,
      TestingBody,
      CreatedBy,
      CreatedAt,
      LastChangedBy,
      LastChangedAt,

      ProductType,
      ProductGroup,
      CompanyCode,
      Division,
      RegistrationBody,
      RegistrationStatus,

      RecordStatus,

      _ProdComp

}
where
  RecordStatus = 'None'
