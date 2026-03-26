/*-----------------------------------------------------------*
*CDS-View Payment Certification------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_I_PPM_CURRNTPAY -------------------------------*
*CDS Description : CDS View for Payment Certificate CurrPay--*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Ishara Maduranga (TM6753)  |  20250605  | DS4K901950--------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/

@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS View for Payment Certificate CurrPay'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PPM_CURRNTPAYhdr
  as select from zppm_pc as payCerticurpay
{
  key payCerticurpay.pc_number,
  key payCerticurpay.project,
  key payCerticurpay.wbselement,
  key payCerticurpay.purchaseorder,
  key payCerticurpay.purchaseorderitem,
      payCerticurpay.supplier,
      payCerticurpay.purchaseorderitemtext,
      payCerticurpay.wbsdescription,
      @Semantics.amount.currencyCode : 'documentcurrency'
      payCerticurpay.pc_wipam,
      @Semantics.amount.currencyCode : 'documentcurrency'
      payCerticurpay.pc_varad1,
      @Semantics.amount.currencyCode : 'documentcurrency'
      payCerticurpay.pc_varom1,
      @Semantics.amount.currencyCode : 'documentcurrency'
      payCerticurpay.pc_matons,
      @Semantics.amount.currencyCode : 'documentcurrency'
      payCerticurpay.pc_matrec,
      @Semantics.amount.currencyCode : 'documentcurrency'
      payCerticurpay.pc_advpym,
      @Semantics.amount.currencyCode : 'documentcurrency'
      payCerticurpay.pc_advpymrec,
      @Semantics.amount.currencyCode : 'documentcurrency'
      payCerticurpay.pc_lessret,
      @Semantics.amount.currencyCode : 'documentcurrency'
      payCerticurpay.pc_revret,
      @Semantics.amount.currencyCode : 'documentcurrency'
      payCerticurpay.pc_contded,
      @Semantics.amount.currencyCode : 'documentcurrency'
      payCerticurpay.pc_tax,
      payCerticurpay.documentcurrency

}
