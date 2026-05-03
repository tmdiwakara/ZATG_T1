/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_R_MDA_PROD_REG    -----------------------------------------*
*CDS Description : Manage Product Registration Root View-----------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Thushara Samaradiwakara (TM6389)   |  20250227     | DS4K901770       --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Manage Product Registration'
@Metadata.ignorePropagatedAnnotations: false
@ObjectModel.usageType:{
 serviceQuality: #C,
 sizeCategory: #XL,
 dataClass: #MIXED
}
define root view entity Z_R_MDA_PROD_REG
  as select from Z_I_MDA_PROD_REG_INFO as _Info
  association [1]    to I_Product                  as _Product               on _Info.Material = _Product.Product
  association [0..*] to Z_I_MDA_PRODUCTCOMPANYLIST as _ProdComp              on $projection.Material = _ProdComp.Product
  association [1]    to Z_I_MDA_PRODREGSTATUS      as _KSARegStatusSABERSASO on $projection.KSARegistrationStatusSABERSA = _KSARegStatusSABERSASO.Regstatus
  association [1]    to Z_I_MDA_PRODREGSTATUS      as _KSARegStatusGSO       on $projection.KSARegistrationStatusGSO = _KSARegStatusGSO.Regstatus
  association [1]    to Z_I_MDA_PRODREGSTATUS      as _KSARegStatusSFDA      on $projection.KSARegistrationStatusSFDA = _KSARegStatusSFDA.Regstatus
  association [1]    to Z_I_MDA_PRODREGSTATUS      as _KuwaitMOHRegStatus    on $projection.KuwaitMOHRegistrationStatus = _KuwaitMOHRegStatus.Regstatus
  association [1]    to Z_I_MDA_PRODREGSTATUS      as _KuwaitPAIRegStatus    on $projection.KuwaitPAIRegistrationStatus = _KuwaitPAIRegStatus.Regstatus
  association [1]    to Z_I_MDA_PRODREGSTATUS      as _BahrainMOHRegStatus   on $projection.BahrainMOHRegistrationStatus = _BahrainMOHRegStatus.Regstatus
  association [1]    to Z_I_MDA_PRODREGSTATUS      as _QatarQOSRegStatus     on $projection.QatarQOSRegistrationStatus = _QatarQOSRegStatus.Regstatus
  association [1]    to Z_I_MDA_PRODREGSTATUS      as _OmanMQCRegStatus      on $projection.OmanMQCRegistrationStatus = _OmanMQCRegStatus.Regstatus
  association [1]    to Z_I_MDA_PRODREGSTATUS      as _UAEDMRegStatus        on $projection.UAEDMRegistrationStatus = _UAEDMRegStatus.Regstatus
  association [1]    to Z_I_MDA_PRODREGSTATUS      as _UAEMoIATRegStatus     on $projection.UAEMoIATRegistrationStatus = _UAEMoIATRegStatus.Regstatus
{
  key _Info.Material,
      _Product.Brand,
      _Info.VPN,
      _Product.ProductStandardID as Barcode,
      _Product.ProductExternalID,
      @ObjectModel.foreignKey.association: '_ProductType'
      @ObjectModel.text.association: '_ProductTypeName'
      @ObjectModel.sapObjectNodeTypeReference:'ProductType'
      _Product.ProductType,
      @ObjectModel.foreignKey.association: '_ProductGroup_2'
      @ObjectModel.text.association: '_ProductGroupText_2'
      @ObjectModel.sapObjectNodeTypeReference:'ProductGroup'
      _Product.ProductGroup,
      @ObjectModel.foreignKey.association: '_Division'
      @ObjectModel.text.association: '_DivisionText'
      _Product.Division,
      //_ProdComp.CompanyCode as COMP,
      cast('' as bukrs )         as CompanyCode,
      cast('' as zchar20 )       as RegistrationBody,
      cast('' as zregstatus)     as RegistrationStatus,
      _Product._Text[1: Language = $session.system_language ].ProductName,
      _Product.CountryOfOrigin,
      _Product.CountryOfOrigin   as CountryOfOriginVH,
      _Info.ImportCode,
      _Info.HSExportCodeforKSA,
      @ObjectModel.foreignKey.association: '_KSARegStatusSABERSASO'
      _Info.KSARegistrationStatusSABERSA,
      _Info.KSACertificateNumberSABERSASO,
      _Info.KSASpecificValiditySABERSASO,
      _Info.KSAAlertSABER,
      @ObjectModel.foreignKey.association: '_KSARegStatusGSO'
      _Info.KSARegistrationStatusGSO,
      _Info.KSACertificateNumberGSO,
      _Info.KSASpecificValidityGSO,
      _Info.KSAAlertGSO,
      @ObjectModel.foreignKey.association: '_KSARegStatusSFDA'
      _Info.KSARegistrationStatusSFDA,
      _Info.KSACertificateNumberSFDA,
      _Info.KSASpecificValiditySFDA,
      _Info.KSAAlertSFDA,
      _Info.HSExportCodeforKuwait,
      @ObjectModel.foreignKey.association: '_KuwaitMOHRegStatus'
      _Info.KuwaitMOHRegistrationStatus,
      _Info.KuwaitCertificateNumberMOH,
      _Info.KuwaitSpecificValidityMOH,
      _Info.KuwaitAlertMOH,
      @ObjectModel.foreignKey.association: '_KuwaitPAIRegStatus'
      _Info.KuwaitPAIRegistrationStatus,
      _Info.KuwaitCertificateNumberPAI,
      _Info.KuwaitSpecificValidityPAI,
      _Info.KuwaitAlertPAI,
      _Info.HSExportCodeforBahrain,
      @ObjectModel.foreignKey.association: '_BahrainMOHRegStatus'
      _Info.BahrainMOHRegistrationStatus,
      _Info.BahrainCertificateNumberMOH,
      _Info.BahrainSpecificValidityMOH,
      _Info.BahrainAlertMOH,
      @ObjectModel.foreignKey.association: '_QatarQOSRegStatus'
      _Info.QatarQOSRegistrationStatus,
      _Info.HSExportCodeforQatar,
      _Info.QatarCertificateNumberQOS,
      _Info.QatarSpecificValidityQOS,
      _Info.QatarAlertQAS,
      @ObjectModel.foreignKey.association: '_OmanMQCRegStatus'
      _Info.OmanMQCRegistrationStatus,
      _Info.HSExportCodeforOman,
      _Info.OmanCertificateNumberMQC,
      _Info.OmanSpecificValidityMQC,
      _Info.OmanAlertMQC,
      @ObjectModel.foreignKey.association: '_UAEDMRegStatus'
      _Info.UAEDMRegistrationStatus,
      _Info.HSExportCodeforUAEDM,
      _Info.UAECertificateNumberDM,
      _Info.UAESpecificValidityDM,
      _Info.UAEAlertDM,
      @ObjectModel.foreignKey.association: '_UAEMoIATRegStatus'
      _Info.UAEMoIATRegistrationStatus,
      _Info.HSExportCodeforUAEMoIAT,
      _Info.UAECertificateNumberMoIAT,
      _Info.UAESpecificValidityMoIAT,
      _Info.UAEAlertMoIAT,
      _Info.PCNumber,
      _Info.PCStartDate,
      _Info.PCEndDate,
      _Info.NotifyingBody,
      _Info.TestReportNumber,
      _Info.TestReportStartDate,
      _Info.TestReportEndDate,
      _Info.TestingBody,
      _Info.CreatedBy,
      _Info.CreatedAt,
      _Info.LastChangedBy,
      _Info.LastChangedAt,
      _Info.RecordStatus,

      //Error Infomation
      Material_E,
      KSASpecificValiditySABERSASO_E,
      KSASpecificValidityGSO_E,
      KSASpecificValiditySFDA_E,
      KuwaitSpecificValidityMOH_E,
      KuwaitSpecificValidityPAI_E,
      BahrainSpecificValidityMOH_E,
      QatarSpecificValidityQOS_E,
      OmanSpecificValidityMQC_E,
      UAESpecificValidityDM_E,
      UAESpecificValidityMoIAT_E,

      PCStartDate_E,
      PCEndDate_E,
      TestReportStartDate_E,
      TestReportEndDate_E,

      KSARegistrationStatusSABERSA_E,
      KSARegistrationStatusGSO_E,
      KSARegistrationStatusSFDA_E,
      KuwaitMOHRegistrationStatus_E,
      KuwaitPAIRegistrationStatus_E,
      BahrainMOHRegistrationStatus_E,
      QatarQOSRegistrationStatus_E,
      OmanMQCRegistrationStatus_E,
      UAEDMRegistrationStatus_E,
      UAEMoIATRegistrationStatus_E,

      _Product._ProductType,
      _Product._ProductTypeName,
      _Product._ProductGroup_2,
      _Product._ProductGroupText_2,
      _Product._Division,
      _Product._DivisionText,

      _ProdComp,
      _KSARegStatusSABERSASO,
      _KSARegStatusGSO,
      _KSARegStatusSFDA,
      _KuwaitMOHRegStatus,
      _KuwaitPAIRegStatus,
      _BahrainMOHRegStatus,
      _QatarQOSRegStatus,
      _OmanMQCRegStatus,
      _UAEDMRegStatus,
      _UAEMoIATRegStatus
}
