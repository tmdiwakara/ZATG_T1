/*-----------------------------------------------------------*
*CDS-View Payment Certification------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_I_PPM_CURRNTPAY -------------------------------*
*CDS Description : CDS View for Payment Certificate OrigiCon-*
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
define view entity Z_I_PPM_ORIGICONTRA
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
      payCerticurpay.pc_ogval,
      @Semantics.amount.currencyCode : 'documentcurrency'
      payCerticurpay.pc_varad,
      @Semantics.amount.currencyCode : 'documentcurrency'
      payCerticurpay.pc_totval,
      @Semantics.amount.currencyCode : 'documentcurrency'
      payCerticurpay.pc_pcogwip,
      @Semantics.amount.currencyCode : 'documentcurrency'
      payCerticurpay.pc_pcogvad,
      @Semantics.amount.currencyCode : 'documentcurrency'
      payCerticurpay.pc_pcogvom,
      @Semantics.amount.currencyCode : 'documentcurrency'
      payCerticurpay.pc_pcogmton,
      @Semantics.amount.currencyCode : 'documentcurrency'
      payCerticurpay.pc_pcogmtrec,
      @Semantics.amount.currencyCode : 'documentcurrency'
      payCerticurpay.pc_pcogadvpy,
      payCerticurpay.documentcurrency

}
