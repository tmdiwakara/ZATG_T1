/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_I_MDA_PRODREG_EXCEL  --------------------------------------*
*CDS Description :Prod Reg Excel Form Template               ------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Thushara Samaradiwakara (TM6389)   |  20250625     | DS4K901770       --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Prod Reg Excel Form Template'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #C,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_MDA_PRODREG_EXCEL
  as select from Z_R_MDA_PROD_REG
{
      @EndUserText.label: 'Material Number'
  key Material,
      @EndUserText.label: 'Brand'
      Brand,
      @EndUserText.label: 'VPN'
      VPN,
      @EndUserText.label: 'Barcode'
      Barcode,
      @EndUserText.label: 'Description'
      ProductName,
      @EndUserText.label: 'Country Of Origin'
      CountryOfOrigin,
      @EndUserText.label: '(HS) Import Code '
      ImportCode,

      @EndUserText.label: '(HS) Export Code for KSA'
      HSExportCodeforKSA,
      @EndUserText.label: 'KSA Registration Status SABER/SASO'
      KSARegistrationStatusSABERSA,
      @EndUserText.label: 'KSA Certificate Number SABER/SAO'
      KSACertificateNumberSABERSASO,
      @EndUserText.label: 'KSA Specific Validity SABER/SASO'
      KSASpecificValiditySABERSASO,

      @EndUserText.label: 'KSA Registration Status - GSO'
      KSARegistrationStatusGSO,
      @EndUserText.label: 'KSA Certificate Number - GSO'
      KSACertificateNumberGSO,
      @EndUserText.label: 'KSA Specific Validity - GSO'
      KSASpecificValidityGSO,

      @EndUserText.label: 'KSA Registration Status - SFDA'
      KSARegistrationStatusSFDA,
      @EndUserText.label: 'KSA Certificate Number - SFDA'
      KSACertificateNumberSFDA,
      @EndUserText.label: 'KSA Specific Validity - SFDA'
      KSASpecificValiditySFDA,

      @EndUserText.label: '(HS) Export Code for Kuwait'
      HSExportCodeforKuwait,
      @EndUserText.label: 'Kuwait Registration Status - MOH'
      KuwaitMOHRegistrationStatus,
      @EndUserText.label: 'Kuwait Certificate Number - MOH'
      KuwaitCertificateNumberMOH,
      @EndUserText.label: 'Kuwait Specific Validity - MOH'
      KuwaitSpecificValidityMOH,

      @EndUserText.label: 'Kuwait Registration Status - PAI'
      KuwaitPAIRegistrationStatus,
      @EndUserText.label: 'Kuwait Certificate Number - PAI'
      KuwaitCertificateNumberPAI,
      @EndUserText.label: 'Kuwait Specific Validity - PAI'
      KuwaitSpecificValidityPAI,

      @EndUserText.label: '(HS) Export Code for Bahrain'
      HSExportCodeforBahrain,
      @EndUserText.label: 'Bahrain Registration Status - MOH'
      BahrainMOHRegistrationStatus,
      @EndUserText.label: 'Bahrain Certificate Number'
      BahrainCertificateNumberMOH,
      @EndUserText.label: 'Bahrain Specific Validity'
      BahrainSpecificValidityMOH,

      @EndUserText.label: '(HS) Export Code for Qatar'
      HSExportCodeforQatar,
      @EndUserText.label: 'Qatar Registration Status - QOS'
      QatarQOSRegistrationStatus,
      @EndUserText.label: 'Qatar Certificate Number'
      QatarCertificateNumberQOS,
      @EndUserText.label: 'Qatar Specific Validity'
      QatarSpecificValidityQOS,

      @EndUserText.label: '(HS) Export Code for Oman'
      HSExportCodeforOman,
      @EndUserText.label: 'Oman Registration Status - MQC'
      OmanMQCRegistrationStatus,
      @EndUserText.label: 'Oman Certificate Number'
      OmanCertificateNumberMQC,
      @EndUserText.label: 'Oman Specific Validity'
      OmanSpecificValidityMQC,

      @EndUserText.label: '(HS) Export Code for UAE - DM'
      HSExportCodeforUAEDM,
      @EndUserText.label: 'UAE Registration Status - DM'
      UAEDMRegistrationStatus,
      @EndUserText.label: 'UAE Certificate Number - DM'
      UAECertificateNumberDM,
      @EndUserText.label: 'UAE Specific Validity - DM'
      UAESpecificValidityDM,

      @EndUserText.label: '(HS) Export Code for UAE - MoIAT'
      HSExportCodeforUAEMoIAT,
      @EndUserText.label: 'UAE Registration Status - MoIAT'
      UAEMoIATRegistrationStatus,
      @EndUserText.label: 'UAE Certificate Number - MoIAT'
      UAECertificateNumberMoIAT,
      @EndUserText.label: 'UAE Specific Validity - MoIAT'
      UAESpecificValidityMoIAT,

      @EndUserText.label: 'PC Number'
      PCNumber,
      @EndUserText.label: 'PC Start Date'
      PCStartDate,
      @EndUserText.label: 'PC End Date'
      PCEndDate,
      @EndUserText.label: 'Notifying Body'
      NotifyingBody,
      @EndUserText.label: 'Test Report Number'
      TestReportNumber,
      @EndUserText.label: 'Test Report Start Date'
      TestReportStartDate,
      @EndUserText.label: 'Test Report End Date'
      TestReportEndDate,
      @EndUserText.label: 'Testing Body'
      TestingBody,

      //DO NOT DOWNLOAD
      @EndUserText.label: 'Created By'
      CreatedBy,

      @EndUserText.label: 'Last Changed By'
      LastChangedBy,

      //Filter Property
      CompanyCode,
      ProductType,
      ProductGroup,
      Division,
      CountryOfOriginVH,
      RegistrationBody,
      RegistrationStatus
}
where
  RecordStatus = 'None'
