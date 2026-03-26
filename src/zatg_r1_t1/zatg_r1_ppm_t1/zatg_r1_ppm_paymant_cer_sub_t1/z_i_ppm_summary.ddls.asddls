/*-----------------------------------------------------------*
*CDS-View Payment Certification------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_I_PPM_SUMMARY ---------------------------------*
*CDS Description : Payment Certificate Summary --------------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Ishara Maduranga (TM6753)  |  20250605  | DS4K901950--------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/

@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS View for Payment Certificate Summary'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PPM_SUMMARY
  as select from zppm_pc as payCertiSume
{
  key payCertiSume.pc_number,
  key payCertiSume.project,
  key payCertiSume.wbselement,
  key payCertiSume.purchaseorder,
  key payCertiSume.purchaseorderitem,
      payCertiSume.purchaseorderitemtext,
      payCertiSume.supplier,
      payCertiSume.pc_crtd,
      payCertiSume.pc_month,
      payCertiSume.pc_text,
      @Semantics.amount.currencyCode : 'documentcurrency' @Aggregation.default:#SUM
      payCertiSume.pc_advpym,
      @Semantics.amount.currencyCode : 'documentcurrency' @Aggregation.default:#SUM
      payCertiSume.pc_wipam,
      @Semantics.amount.currencyCode : 'documentcurrency' @Aggregation.default:#SUM
      payCertiSume.pc_matons,
      @Semantics.amount.currencyCode : 'documentcurrency' @Aggregation.default:#SUM
      payCertiSume.pc_advpymrec,
      @Semantics.amount.currencyCode : 'documentcurrency' @Aggregation.default:#SUM
      payCertiSume.pc_contded,
      @Semantics.amount.currencyCode : 'documentcurrency' @Aggregation.default:#SUM
      payCertiSume.pc_lessret,
      @Semantics.amount.currencyCode : 'documentcurrency' @Aggregation.default:#SUM
      payCertiSume.pc_revret,
      @Semantics.amount.currencyCode : 'documentcurrency' @Aggregation.default:#SUM
      payCertiSume.pc_netcer,
      @Semantics.amount.currencyCode : 'documentcurrency' @Aggregation.default:#SUM
      payCertiSume.pc_tax,
      @Semantics.amount.currencyCode : 'documentcurrency' @Aggregation.default:#SUM
      payCertiSume.pc_totpay,
      payCertiSume.documentcurrency

}
