/*-----------------------------------------------------------*
*CDS : Root view for Payment Certificate --------------------*
*------------------------------------------------------------*
*CDS Name : Z_R_PPM_PAYMENTCERTIFICATE ---=------------------*
*CDS Description :Root view for Payment Certificate----------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Vidura Amarakoon (TM6532)  |  20250601  | DS4K901950--------*
*Description : Initial Development --------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: '##GENERATED ZPPM_PC'
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_R_PPM_PAYMENTCERTIFICATE
  as select from zppm_pc as PaymentCertificate

  association        to Z_R_PPM_PCSTATUS             as _StatusText                 on  $projection.PCStatus = _StatusText.PcStatus
  association        to I_BusinessPartner            as _BusinessPartner            on  $projection.Supplier = _BusinessPartner.BusinessPartner
  association        to I_PaymentTermsConditionsText as _PaymentTermsConditionsText on  $projection.PCPayTerm = _PaymentTermsConditionsText.PaymentTerms
  association [0..1] to Z_I_ProjectBasicData         as _project                    on  $projection.Project = _project.Project

  association        to Z_C_PPM_PreviousCumulatives  as _PreviousCumulatives        on  _PreviousCumulatives.PurchaseOrder     = PaymentCertificate.purchaseorder
                                                                                    and _PreviousCumulatives.PurchaseOrderItem = PaymentCertificate.purchaseorderitem
                                                                                    and _PreviousCumulatives.WBSElement        = PaymentCertificate.wbselement
                                                                                    and _PreviousCumulatives.Project           = PaymentCertificate.project
  association        to Z_I_PPM_PreviousPaymentCert  as _PreviousPaymentCert        on  _PreviousPaymentCert.PurchaseOrder     = PaymentCertificate.purchaseorder
                                                                                    and _PreviousPaymentCert.PurchaseOrderItem = PaymentCertificate.purchaseorderitem
                                                                                    and _PreviousPaymentCert.WBSElement        = PaymentCertificate.wbselement
                                                                                    and _PreviousPaymentCert.Project           = PaymentCertificate.project

  association        to Z_C_PPM_MPLR_CONSTANTS       
  
  as _MPLR_Constants                  on  _MPLR_Constants.PurchaseOrder     = $projection.PurchaseOrder
                                                                                    and _MPLR_Constants.PurchaseOrderItem = $projection.PurchaseOrderItem
                                                                                    
  association [1] to Z_C_PPM_UIExcludeCompanyCode    as _ExcludeCompanyCode on $projection.PurchaseOrder = _ExcludeCompanyCode.PurchaseOrder

{
  key pc_number                                as PCNumber,
  key project                                  as Project,
  key wbselement                               as WBSElement,
  key purchaseorder                            as PurchaseOrder,
  key purchaseorderitem                        as PurchaseOrderItem,
      supplier                                 as Supplier,
      pc_text                                  as PCText,
      projectdescription                       as ProjectDescription,
      wbsdescription                           as WBSDescription,
      purchaseorderitemtext                    as PurchaseOrderItemText,
      pc_month                                 as PCMonth,
      pc_type                                  as PCType,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      pc_ogval                                 as PCOgVal,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      pc_varad                                 as PCVarAd,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      pc_varom                                 as PCVarOm,
      pc_due_date                              as PCDueDate,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      pc_totval                                as PCTotVal,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      pc_wipam                                 as PCWipAm,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      pc_varad1                                as PCVarAd1,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      pc_varom1                                as PCVaRom1,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      pc_matons                                as PCMatOns,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      pc_matrec                                as PCMatRec,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      pc_totcomp                               as PCTotComp,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      pc_advpym                                as PCAdvPym,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      pc_advpymrec                             as PCAdvPymRec,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      pc_lessret                               as PCLessRet,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      pc_revret                                as PCRevRet,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      pc_contded                               as PCContDed,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      pc_netcer                                as PCNetCer,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      pc_tax                                   as PCTax,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      pc_totpay                                as PCTotPay,
      pc_varno                                 as PCVarNo,
      pc_payterm                               as PCPayTerm,
      pc_crtpl                                 as PCCrTpl,
      pc_wrkcpm                                as PCWrkCpm,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      pc_paysec                                as PCPaySec,
      pc_advpaychq                             as PCAdvPayChq,
      pc_advpaybng                             as PCAdvPayBng,
      //@Semantics.user.createdBy: true
      pc_qc                                    as PCQc,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      pc_perbnk                                as PCPerBnk,
      pc_poc                                   as PCPoc,
      pc_status                                as PCStatus,
      pc_crtd                                  as PCCrtd,
      pc_crntappr                              as PCCrntAppr,
      pc_log                                   as PCLog,

      pc_amndpayterm                           as PCAmndPayTerm,
      pc_paymenb2b                             as PCPaymenB2B,
      pc_paymenurg                             as PCPaymenUrg,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      pc_pcogwip                               as PCPcOgWip,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      pc_pcogvad                               as PCPcOgVad,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      pc_pcogvom                               as PCPcOgVom,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      pc_pcogmton                              as PCPcOgMtOn,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      pc_pcogmtrec                             as PCPcOgMtRec,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      pc_pcogadvpy                             as PCPcOgAdvPy,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      pc_pcogadvrec                            as PCPcOgAdvRec,
      pc_pctxtwip                              as PCPcTxtWip,
      pc_pctxtvad                              as PCPcTxtVad,
      pc_pctxtvom                              as PCPcTxtVom,
      pc_pctxtmton                             as PCPcTxtMtOn,
      pc_pctxtmtrec                            as PCPcTxtMtRec,
      pc_pctxtadvpy                            as PCPctxtAdvPy,
      pc_pctxtadvrec                           as PCPcTxtAdvRec,
      pc_ctrins                                as PCCtrIns,
      pc_paysecd                               as PCPaySecD,
      pc_advpaybngd                            as PCAdvPayBngD,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      pc_cdwipam                               as PCCdWipAm,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      pc_cdvarad1                              as PCCdVarAd1,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      pc_cdvarom1                              as PCCdVarOm1,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      pc_cdmatons                              as PCCdmatOns,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      pc_cdmatrec                              as PCCdMatRec,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      pc_cdtotcomp                             as PCCdTotComp,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      pc_cdadvpym                              as PCCdAdvPym,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      pc_cdadvpymrec                           as PCCdAdvPymRec,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      pc_cdlessret                             as PCCdLessRet,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      pc_cdrevret                              as PCCdRevRet,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      pc_cdcontded                             as PCCdContDed,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      pc_cdnetcer                              as PCCdNetCer,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      pc_cdtax                                 as PCCdTax,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      pc_cdtotpay                              as PCCdTotPay,
      pc_addr                                  as PCAddr,
      documentcurrency                         as DocumentCurrency,
      documentcurrency                         as Currency,
      performanceperiodstartdate               as PerformancePeriodStartDate,
      performanceperiodenddate                 as PerformancePeriodEndDate,

      @Semantics.user.createdBy: true
      created_by                               as CreatedBy,
      @Semantics.businessDate.at: true
      created_date                             as CreatedDate,
      @Semantics.user.lastChangedBy: true
      changed_by                               as ChangedBy,
      changed_date                             as ChangedDate,
      @Semantics.user.localInstanceLastChangedBy: true
      last_changed_by                          as LastChangedBy,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      last_changed_at                          as LastChangedAt,
      @Semantics.systemDateTime.lastChangedAt: true
      local_last_changed_at                    as LocalLastChangedAt,
      _StatusText,

      //cast ('' as md_supplier_name) as SupplierName,
      _BusinessPartner.BusinessPartnerFullName as SupplierName,
      // First Column
      //cast ('' as abap.char(200)) as PaymentDetails,
      cast ('' as abap.char(200))              as WorkInProgress,
      cast ('' as abap.char(200))              as VariationsAddition,
      cast ('' as abap.char(200))              as VarrationsOmission,
      cast ('' as abap.char(200))              as MaterialOnsite,
      cast ('' as abap.char(200))              as MaterialOnsiteRecovered,
      cast ('' as abap.char(200))              as TotalWorkCmpleted,
      cast ('' as abap.char(200))              as AdvancePayment,
      cast ('' as abap.char(200))              as AdvancePaymentRecovery,
      cast ('' as abap.char(200))              as RetentionHeldToDate,
      cast ('' as abap.char(200))              as ReleaseRetention,
      cast ('' as abap.char(200))              as ContraCharges,
      cast ('' as abap.char(200))              as NetAmountCertified,
      cast ('' as abap.char(200))              as VAT,
      cast ('' as abap.char(200))              as TotalPayable,

      // First Row
      cast ('' as abap.char(200))              as PaymentDetails,
      cast ('' as abap.char(200))              as OriginalContract,
      cast ('' as abap.char(200))              as PreviousCumulative,
      cast ('' as abap.char(200))              as CumulativeToDate,
      cast ('' as abap.char(200))              as Cvrrent,
      cast ('' as abap.char(200))              as Remarks,


      _BusinessPartner,
      _PaymentTermsConditionsText,
      _PreviousPaymentCert,
      _MPLR_Constants,
      _ExcludeCompanyCode,

      _PreviousCumulatives,
      pc_paymenb2b                             as PayTermbtb,
      pc_paymenurg                             as payTermUrg,
      pc_advpaychq                             as advPayChq,
      pc_advpaybng                             as advPayBng,

      ats_subcon_no                            as ATSSubconNo,

      prof_indem                               as ProfessionalIndemnity,
      workmen_comp_expiry_date                 as WorkmenCompExpiryDate,
      prof_indem_expiry_date                   as ProfessionalIndemExpiryDate,
      cheque_expiry_date                       as ChequeExpiryDate,
      bank_guarantee_expiry_date               as BankGuaranteeExpiryDate,

      cast('' as zppmpcnumr)                   as PCNumberEntered,

      _project.ResponsiblePerson
}
