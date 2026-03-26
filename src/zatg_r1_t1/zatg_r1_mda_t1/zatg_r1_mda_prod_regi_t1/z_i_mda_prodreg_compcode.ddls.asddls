@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Registration with Company Code'
@Metadata.ignorePropagatedAnnotations: false
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_MDA_PRODREG_COMPCODE
  as select from    Z_I_MDA_PRODREG_EXCEL      as _main
    left outer join Z_I_MDA_PRODUCTCOMPANYLIST as _ProdComp on _main.Material = _ProdComp.Product
{
  key _main.Material,
  key _ProdComp.CompanyCode,
      _main.Brand,
      _main.VPN,
      _main.Barcode,
      _main.ProductName,
      _main.CountryOfOrigin,
      _main.ImportCode,
      _main.HSExportCodeforKSA,
      _main.KSARegistrationStatusSABERSA,
      _main.KSACertificateNumberSABERSASO,
      _main.KSASpecificValiditySABERSASO,
      _main.KSARegistrationStatusGSO,
      _main.KSACertificateNumberGSO,
      _main.KSASpecificValidityGSO,
      _main.KSARegistrationStatusSFDA,
      _main.KSACertificateNumberSFDA,
      _main.KSASpecificValiditySFDA,
      _main.HSExportCodeforKuwait,
      _main.KuwaitMOHRegistrationStatus,
      _main.KuwaitCertificateNumberMOH,
      _main.KuwaitSpecificValidityMOH,
      _main.KuwaitPAIRegistrationStatus,
      _main.KuwaitCertificateNumberPAI,
      _main.KuwaitSpecificValidityPAI,
      _main.HSExportCodeforBahrain,
      _main.BahrainMOHRegistrationStatus,
      _main.BahrainCertificateNumberMOH,
      _main.BahrainSpecificValidityMOH,
      _main.HSExportCodeforQatar,
      _main.QatarQOSRegistrationStatus,
      _main.QatarCertificateNumberQOS,
      _main.QatarSpecificValidityQOS,
      _main.HSExportCodeforOman,
      _main.OmanMQCRegistrationStatus,
      _main.OmanCertificateNumberMQC,
      _main.OmanSpecificValidityMQC,
      _main.HSExportCodeforUAEDM,
      _main.UAEDMRegistrationStatus,
      _main.UAECertificateNumberDM,
      _main.UAESpecificValidityDM,
      _main.HSExportCodeforUAEMoIAT,
      _main.UAEMoIATRegistrationStatus,
      _main.UAECertificateNumberMoIAT,
      _main.UAESpecificValidityMoIAT,
      _main.PCNumber,
      _main.PCStartDate,
      _main.PCEndDate,
      _main.NotifyingBody,
      _main.TestReportNumber,
      _main.TestReportStartDate,
      _main.TestReportEndDate,
      _main.TestingBody,
      _main.CreatedBy,
      _main.LastChangedBy
}
