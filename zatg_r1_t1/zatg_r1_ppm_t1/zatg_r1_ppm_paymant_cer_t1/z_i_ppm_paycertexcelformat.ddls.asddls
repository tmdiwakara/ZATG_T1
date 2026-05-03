/*-----------------------------------------------------------*
*CDS-CDS view for Payment Cert General Info------------------*
*------------------------------------------------------------*
*CDS Name : Z_C_PPM_PAYMENTCERTIFICATE ----------------------*
*CDS Description : Projection View for ----------------------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Vidura Amarakoon (TM6532)  |  20250601  | DS4K901950--------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@EndUserText.label: 'Interface View for Z_R_PPM_PAYMENTCERTIFICATE'
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PPM_PayCertExcelFormat
  as select from Z_R_PPM_PAYMENTCERTIFICATE
{
  PCNumberEntered              ,
  Project,
  WBSElement,
  PurchaseOrder,
  PurchaseOrderItem,
  Supplier,
  PCText                as PaymentCertificateNotes,
  ProjectDescription    as ProjectName,
  WBSDescription,
  PurchaseOrderItemText as ShortText,
  PCMonth               as PaymentCertificateMonthYear,
  PCType                as PaymentCertificateType,
  PCOgVal               as POOriginalContractValue,
  PCVarAd               as POVariationAddition,
  PCVarOm               as POVariationOmission,
  PCTotVal              as FinalContractValue,
  PCWipAm               as WorkInProgress,
  PCVarAd1              as VariationAddition,
  PCVaRom1              as VariationOmission,
  PCMatOns              as MaterialOnsite,
  PCMatRec              as MaterialsRecovered,
  PCTotComp             as TotalWorkCompleted,
  PCAdvPym              as AdvancePayment,
  PCAdvPymRec           as AdvPaymentRecovery,
  PCLessRet             as LessRetention,
  PCRevRet              as RetentionReversal,
  PCContDed             as ContraDeductions,
  PCNetCer              as NetAmountCertified,
  PCTax                 as Tax,
  PCTotPay              as TotalPayable,
  PCVarNo               as VariationOrderNumber,
  PCPayTerm             as PaymentTerms,
  PCCrTpl               as ContractorsAllRisksAndTPL,
  PCWrkCpm              as WorkmensCompensation,
  PCPaySec              as AdvancePaymentSecurity,
  PCAdvPayChq           as Cheque,
  PCAdvPayBng           as BankGuarantee,
  PCQc                  as ProjectQS,
  PCPerBnk              as BankGuaranteeAmount,
  PCPoc                 as PercentageOfCompletion,
  PCStatus              as PaymentCertificateStatus,
  PCCrtd                as Creationdate,
  PCAmndPayTerm         as AmendedPaymentTerms,
  PCPaymenB2B           as PaymentTermsBacktoBack,
  PCPaymenUrg           as PaymentTermsUrgent,
  PCPcOgWip             as OrigContractWIP,
  PCPcOgVad             as OrigContractVariationAddition,
  PCPcOgVom             as OrigContractVariationOmission,
  PCPcOgMtOn            as OrigContractMaterialOnsite,
  PCPcOgMtRec           as OrigContractMaterialRecovered,
  PCPcOgAdvPy           as OrigContractAdvancePayment,
  PCPcOgAdvRec          as OrigContractAdvancePayRecovery,
  PCPcTxtWip            as TextWinProgress,
  PCPcTxtVad            as TextVariationAddition,
  PCPcTxtVom            as TextVariationOmission,
  PCPcTxtMtOn           as TextMaterialOnsite,
  PCPcTxtMtRec          as TextMaterialRecovered,
  PCPctxtAdvPy          as TextAdvancePayment,
  PCPcTxtAdvRec         as TextAdvancePaymentRecovery,
  PCCtrIns              as ContractInsurances,
  PCPaySecD             as AdvancepaymentsecurityDate,
  PCAdvPayBngD          as AdvPaymentBankguaranteeDate,
  PCCdWipAm             as CumToDateWorkInProgressAmount,
  PCCdVarAd1            as CumToDateVariationAddition,
  PCCdVarOm1            as CumToDateVariationOmission,
  PCCdmatOns            as CumToDateMaterialOnsite,
  PCCdMatRec            as CumToDateMaterialsRecovered,
  PCCdTotComp           as CumToDateTotalWorkCompleted,
  PCCdAdvPym            as CumToDateAdvancePayment,
  PCCdAdvPymRec         as CumToDateAdvPaymentRecovery,
  PCCdLessRet           as CumToDateLessRetention,
  PCCdRevRet            as CumToDateRetentionReversal,
  PCCdContDed           as CumToDateContractDeduction,
  PCCdNetCer            as CumToDateNetAmountCertified,
  PCCdTax               as CumToDateTax,
  PCCdTotPay            as CumToDateTotalPayable,
  PCAddr                as Address,
  DocumentCurrency      as Currency,
  Remarks,
  PerformancePeriodStartDate,
  PerformancePeriodEndDate,
  ATSSubconNo           as ATSSubconNo
}
