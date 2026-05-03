@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS View for Payment Certificate PrevCum'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PPM_PREVCUMI
  as select from zppm_pc as payCertiPrevCumi
{
  key payCertiPrevCumi.pc_number,
  key payCertiPrevCumi.project,
  key payCertiPrevCumi.wbselement,
  key payCertiPrevCumi.purchaseorder,
  key payCertiPrevCumi.purchaseorderitem,
      @Semantics.amount.currencyCode : 'documentcurrency'
      payCertiPrevCumi.pc_wipam,
      @Semantics.amount.currencyCode : 'documentcurrency'
      payCertiPrevCumi.pc_varad1,
      @Semantics.amount.currencyCode : 'documentcurrency'
      payCertiPrevCumi.pc_varom1,
      @Semantics.amount.currencyCode : 'documentcurrency'
      payCertiPrevCumi.pc_matons,
      @Semantics.amount.currencyCode : 'documentcurrency'
      payCertiPrevCumi.pc_matrec,
      @Semantics.amount.currencyCode : 'documentcurrency'
      payCertiPrevCumi.pc_advpym,
      @Semantics.amount.currencyCode : 'documentcurrency'
      payCertiPrevCumi.pc_advpymrec,
      @Semantics.amount.currencyCode : 'documentcurrency'
      payCertiPrevCumi.pc_lessret,
      @Semantics.amount.currencyCode : 'documentcurrency'
      payCertiPrevCumi.pc_revret,
      @Semantics.amount.currencyCode : 'documentcurrency'
      payCertiPrevCumi.pc_contded,
      @Semantics.amount.currencyCode : 'documentcurrency'
      payCertiPrevCumi.pc_tax,
      payCertiPrevCumi.documentcurrency
}
