/*-----------------------------------------------------------*
*CDS-View Payment Certification------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_I_PPM_GENERAL ---------------------------------*
*CDS Description : Payment Certificate General --------------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Ishara Maduranga (TM6753)  |  20250605  | DS4K901950--------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/

@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS View for Payment Certificate General'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PPM_GENERAL
  as select from zppm_pc as payCertiGen
{
  key payCertiGen.pc_number,
  key payCertiGen.project,
  key payCertiGen.wbselement,
  key payCertiGen.purchaseorder,
  key payCertiGen.purchaseorderitem,

      payCertiGen.purchaseorderitemtext,
      //payCerti.purchaseorder,
      payCertiGen.supplier,
      //payCerti.pc_number,
      payCertiGen.pc_type,
      payCertiGen.pc_varno,
      //payCerti.zppn_pc_addr,
      //payCerti.performanceperiodenddate,
      //payCerti.performanceperiodstartdat,
      payCertiGen.wbsdescription,
      @Semantics.amount.currencyCode: 'documentcurrency'
      payCertiGen.pc_ogval,
      @Semantics.amount.currencyCode: 'documentcurrency'
      payCertiGen.pc_varad,
      @Semantics.amount.currencyCode: 'documentcurrency'
      payCertiGen.pc_totval,
      payCertiGen.pc_payterm,
      payCertiGen.pc_amndpayterm,
      payCertiGen.pc_month,
      payCertiGen.pc_wrkcpm,
      payCertiGen.pc_crtpl,
      payCertiGen.pc_ctrins,
      @Semantics.amount.currencyCode: 'documentcurrency'
      payCertiGen.pc_paysec,
      payCertiGen.pc_paysecd,
      payCertiGen.pc_advpaybng,
      payCertiGen.pc_advpaybngd,
      payCertiGen.documentcurrency,
      payCertiGen.pc_status,
      payCertiGen.pc_due_date
}
