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
define view entity Z_I_MDA_PRODREG_EXCEL_ERROR
  as select from Z_R_MDA_PROD_REG
{
       @EndUserText.label: 'Material Number'
       //key Material,
  key  case
    when RecordStatus = 'Error' and Material_E is not initial then Material_E
    else Material
    end    as Material,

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
       case
       when RecordStatus = 'Error' and KSARegistrationStatusSABERSA_E is not initial then KSARegistrationStatusSABERSA_E
       else KSARegistrationStatusSABERSA
       end as KSARegistrationStatusSABERSA,

       @EndUserText.label: 'KSA Certificate Number SABER/SAO'
       KSACertificateNumberSABERSASO,
       @EndUserText.label: 'KSA Specific Validity SABER/SASO'
       case
       when RecordStatus = 'Error' and KSASpecificValiditySABERSASO_E is not initial then KSASpecificValiditySABERSASO_E
       else KSASpecificValiditySABERSASO
       end as KSASpecificValiditySABERSASO,

       @EndUserText.label: 'KSA Registration Status GSO'
       case
       when RecordStatus = 'Error' and KSARegistrationStatusGSO_E is not initial then KSARegistrationStatusGSO_E
       else KSARegistrationStatusGSO
       end as KSARegistrationStatusGSO,

       @EndUserText.label: 'KSA Certificate Number GSO'
       KSACertificateNumberGSO,
       @EndUserText.label: 'KSA Specific Validity GSO'
       case
       when RecordStatus = 'Error' and KSASpecificValidityGSO_E is not initial then KSASpecificValidityGSO_E
       else KSASpecificValidityGSO
       end as KSASpecificValidityGSO,

       @EndUserText.label: 'KSA Registration Status SFDA'
       case
       when RecordStatus = 'Error' and KSARegistrationStatusSFDA_E is not initial then KSARegistrationStatusSFDA_E
       else KSARegistrationStatusSFDA
       end as KSARegistrationStatusSFDA,

       @EndUserText.label: 'KSA Certificate Number SFDA'
       KSACertificateNumberSFDA,
       @EndUserText.label: 'KSA Specific Validity SFDA'
       case
       when RecordStatus = 'Error' and KSASpecificValiditySFDA_E is not initial then KSASpecificValiditySFDA_E
       else KSASpecificValiditySFDA
       end as KSASpecificValiditySFDA,

       @EndUserText.label: '(HS) Export Code for Kuwait'
       HSExportCodeforKuwait,
       @EndUserText.label: 'Kuwait MOH Registration Status'
       case
       when RecordStatus = 'Error' and KuwaitMOHRegistrationStatus_E is not initial then KuwaitMOHRegistrationStatus_E
       else KuwaitMOHRegistrationStatus
       end as KuwaitMOHRegistrationStatus,

       @EndUserText.label: 'Kuwait Certificate Number'
       KuwaitCertificateNumberMOH,
       @EndUserText.label: 'Kuwait Specific Validity'
       case
       when RecordStatus = 'Error' and KuwaitSpecificValidityMOH_E is not initial then KuwaitSpecificValidityMOH_E
       else KuwaitSpecificValidityMOH
       end as KuwaitSpecificValidityMOH,

       @EndUserText.label: 'Kuwait PAI Registration Status'
       case
       when RecordStatus = 'Error' and KuwaitPAIRegistrationStatus_E is not initial then KuwaitPAIRegistrationStatus_E
       else KuwaitPAIRegistrationStatus
       end as KuwaitPAIRegistrationStatus,

       @EndUserText.label: 'Kuwait Certificate Number'
       KuwaitCertificateNumberPAI,
       @EndUserText.label: 'Kuwait Specific Validity'
       case
       when RecordStatus = 'Error' and KuwaitSpecificValidityPAI_E is not initial then KuwaitSpecificValidityPAI_E
       else KuwaitSpecificValidityPAI
       end as KuwaitSpecificValidityPAI,

       @EndUserText.label: '(HS) Export Code for Bahrain'
       HSExportCodeforBahrain,
       @EndUserText.label: 'Bahrain MOH Registration Status'
       case
       when RecordStatus = 'Error' and BahrainMOHRegistrationStatus_E is not initial then BahrainMOHRegistrationStatus_E
       else BahrainMOHRegistrationStatus
       end as BahrainMOHRegistrationStatus,

       @EndUserText.label: 'Bahrain Certificate Number'
       BahrainCertificateNumberMOH,
       @EndUserText.label: 'Bahrain Specific Validity'
       case
       when RecordStatus = 'Error' and BahrainSpecificValidityMOH_E is not initial then BahrainSpecificValidityMOH_E
       else BahrainSpecificValidityMOH
       end as BahrainSpecificValidityMOH,

       @EndUserText.label: '(HS) Export Code for Qatar'
       HSExportCodeforQatar,
       @EndUserText.label: 'Qatar QOS Registration Status'
       case
       when RecordStatus = 'Error' and QatarQOSRegistrationStatus_E is not initial then QatarQOSRegistrationStatus_E
       else QatarQOSRegistrationStatus
       end as QatarQOSRegistrationStatus,

       @EndUserText.label: 'Qatar Certificate Number'
       QatarCertificateNumberQOS,
       @EndUserText.label: 'Qatar Specific Validity'
       case
       when RecordStatus = 'Error' and QatarSpecificValidityQOS_E is not initial then QatarSpecificValidityQOS_E
       else QatarSpecificValidityQOS
       end as QatarSpecificValidityQOS,

       @EndUserText.label: '(HS) Export Code for Oman'
       HSExportCodeforOman,
       @EndUserText.label: 'Oman MQC Registration Status'
       case
       when RecordStatus = 'Error' and OmanMQCRegistrationStatus_E is not initial then OmanMQCRegistrationStatus_E
       else OmanMQCRegistrationStatus
       end as OmanMQCRegistrationStatus,

       @EndUserText.label: 'Oman Certificate Number'
       OmanCertificateNumberMQC,
       @EndUserText.label: 'Oman Specific Validity'
       case
       when RecordStatus = 'Error' and OmanSpecificValidityMQC_E is not initial then OmanSpecificValidityMQC_E
       else OmanSpecificValidityMQC
       end as OmanSpecificValidityMQC,

       @EndUserText.label: '(HS) Export Code for UAE'
       HSExportCodeforUAEDM,
       @EndUserText.label: 'UAE DM Registration Status'
       case
       when RecordStatus = 'Error' and UAEDMRegistrationStatus_E is not initial then UAEDMRegistrationStatus_E
       else UAEDMRegistrationStatus
       end as UAEDMRegistrationStatus,

       @EndUserText.label: 'UAE Certificate Number'
       UAECertificateNumberDM,
       @EndUserText.label: 'UAE Specific Validity'
       case
       when RecordStatus = 'Error' and UAESpecificValidityDM_E is not initial then UAESpecificValidityDM_E
       else UAESpecificValidityDM
       end as UAESpecificValidityDM,

       @EndUserText.label: '(HS) Export Code for UAE'
       HSExportCodeforUAEMoIAT,
       @EndUserText.label: 'UAE MoIAT Registration Status'
       case
       when RecordStatus = 'Error' and UAEMoIATRegistrationStatus_E is not initial then UAEMoIATRegistrationStatus_E
       else UAEMoIATRegistrationStatus
       end as UAEMoIATRegistrationStatus,

       @EndUserText.label: 'UAE Certificate Number'
       UAECertificateNumberMoIAT,
       @EndUserText.label: 'UAE Specific Validity'
       case
       when RecordStatus = 'Error' and UAESpecificValidityMoIAT_E is not initial then UAESpecificValidityMoIAT_E
       else UAESpecificValidityMoIAT
       end as UAESpecificValidityMoIAT,

       @EndUserText.label: 'PC Number'
       PCNumber,
       @EndUserText.label: 'PC Start Date'
       case
       when RecordStatus = 'Error' and PCStartDate_E is not initial then PCStartDate_E
       else PCStartDate
       end as PCStartDate,
       @EndUserText.label: 'PC End Date'
       case
       when RecordStatus = 'Error' and PCEndDate_E is not initial then PCEndDate_E
       else PCEndDate
       end as PCEndDate,
       @EndUserText.label: 'Notifying Body'
       NotifyingBody,
       @EndUserText.label: 'Test Report Number'
       TestReportNumber,
       @EndUserText.label: 'Test Report Start Date'
       case
       when RecordStatus = 'Error' and TestReportStartDate_E is not initial then TestReportStartDate_E
       else TestReportStartDate
       end as TestReportStartDate,
       @EndUserText.label: 'Test Report End Date'
       case
       when RecordStatus = 'Error' and TestReportEndDate_E is not initial then TestReportEndDate_E
       else TestReportEndDate
       end as TestReportEndDate,
       @EndUserText.label: 'Testing Body'
       TestingBody,

       //DO NOT DOWNLOAD
       @EndUserText.label: 'Created By'
       CreatedBy,

       @EndUserText.label: 'Last Changed By'
       LastChangedBy
}
where
      RecordStatus  = 'Error'
  and LastChangedBy = $session.user
