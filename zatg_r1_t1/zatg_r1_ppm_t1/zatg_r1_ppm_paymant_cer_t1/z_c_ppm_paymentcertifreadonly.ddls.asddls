/*-----------------------------------------------------------*
*CDSConsumption view for Payment Cert Read-only--------------*
*------------------------------------------------------------*
*CDS Name : Z_C_PPM_PaymentCertifReadonly -------------------*
*CDS Description :Consumption view for Payment Cert Read-only*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Vidura Amarakoon (TM6532)  |  20250601  | DS4K901950--------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@EndUserText.label: 'Consumption view for Payment Cert Read-only'
@Metadata.ignorePropagatedAnnotations: false
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_C_PPM_PaymentCertifReadonly
  provider contract transactional_query
  as projection on Z_R_PPM_PAYMENTCERTIFICATE
{
  key PCNumber,
  key Project,
  key WBSElement,
  key PurchaseOrder,
  key PurchaseOrderItem,
      Supplier,
      PCText,
      ProjectDescription,
      WBSDescription,
      PurchaseOrderItemText,
      PCMonth,
      PCType,
      PCOgVal,
      PCVarAd,
      PCVarOm,
      PCTotVal,
      PCWipAm,
      PCVarAd1,
      PCVaRom1,
      PCMatOns,
      PCMatRec,
      PCTotComp,
      PCAdvPym,
      PCAdvPymRec,
      PCLessRet,
      PCRevRet,
      PCContDed,
      PCNetCer,
      PCTax,
      PCTotPay,
      PCVarNo,
      @ObjectModel.text.element: ['PaymentTermsConditionDesc']
      @UI.textArrangement: #TEXT_ONLY
      PCPayTerm,
      PCCrTpl,
      PCWrkCpm,
      PCPaySec,
      PCAdvPayChq,
      PCAdvPayBng,
      PCQc,
      PCPerBnk,
      PCPoc,
      PCStatus,
      PCCrtd,
      PCAmndPayTerm,
      PCPaymenB2B,
      PCPaymenUrg,
      PCPcOgWip,
      PCPcOgVad,
      PCPcOgVom,
      PCPcOgMtOn,
      PCPcOgMtRec,
      PCPcOgAdvPy,
      PCPcOgAdvRec,
      PCPcTxtWip,
      PCPcTxtVad,
      PCPcTxtVom,
      PCPcTxtMtOn,
      PCPcTxtMtRec,
      PCPctxtAdvPy,
      PCPcTxtAdvRec,
      PCCtrIns,
      PCPaySecD,
      PCAdvPayBngD,
      PCCdWipAm,
      PCCdVarAd1,
      PCCdVarOm1,
      PCCdmatOns,
      PCCdMatRec,
      PCCdTotComp,
      PCCdAdvPym,
      PCCdAdvPymRec,
      PCCdLessRet,
      PCCdRevRet,
      PCCdContDed,
      PCCdNetCer,
      PCCdTax,
      PCCdTotPay,
      PCAddr,
      DocumentCurrency,
      Currency,
      PerformancePeriodStartDate,
      PerformancePeriodEndDate,
      WorkInProgress,
      VariationsAddition,
      VarrationsOmission,
      MaterialOnsite,
      MaterialOnsiteRecovered,
      TotalWorkCmpleted,
      AdvancePayment,
      AdvancePaymentRecovery,
      RetentionHeldToDate,
      ReleaseRetention,
      ContraCharges,
      NetAmountCertified,
      VAT,
      TotalPayable,
      PaymentDetails,
      OriginalContract,
      PreviousCumulative,
      CumulativeToDate,
      Cvrrent,
      Remarks,
      SupplierName,
      PCDueDate,
      ATSSubconNo,
      ProfessionalIndemnity,
      WorkmenCompExpiryDate,
      ProfessionalIndemExpiryDate,
      ChequeExpiryDate,
      BankGuaranteeExpiryDate,
      PCNumberEntered,
      
      _PreviousCumulatives,
      

      _PaymentTermsConditionsText[1:Language = $session.system_language ].PaymentTermsConditionDesc

}
