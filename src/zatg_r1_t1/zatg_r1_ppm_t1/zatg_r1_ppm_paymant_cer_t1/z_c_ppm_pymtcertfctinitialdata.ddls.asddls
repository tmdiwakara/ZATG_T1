@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Payment Certificate Initial Data'
@Metadata.ignorePropagatedAnnotations: false
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_C_PPM_PymtCertfctInitialData
  as select distinct from Z_C_PPM_PAYMENTCERTGENINFO
{
  key PurchaseOrder,
  key PurchaseOrderItem,
  key max(Project)                    as Project,
  key max(WBSElement)                 as WBSElement,
      max(Supplier)                   as Supplier,
      max(ProjectDescription)         as ProjectDescription,
      max(SupplierName)               as SupplierName,
      max(PCVarNo)                    as PCVarNo,
      max(PCAddr)                     as PCAddr,
      max(PurchaseOrderItemText)      as PurchaseOrderItemText,
      max(PerformancePeriodStartDate) as PerformancePeriodStartDate,
      max(PerformancePeriodEndDate)   as PerformancePeriodEndDate,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      max(PCOgVal)                    as PCOgVal,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      max(PCVarAd)                    as PCVarAd,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      max(PCVarOm)                    as PCVarOm,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      max(PCTotVal)                   as PCTotVal,
      max(PCPayTerm)                  as PCPayTerm,
      max(WBSDescription)             as WBSDescription,
      max(PCAdvPayBngD)               as PCAdvPayBngD,
      max(PCPaySecD)                  as PCPaySecD,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      max(PCPaySec)                   as PCPaySec,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      max(PCPerBnk)                   as PCPerBnk,
      max(PCStatus)                   as PCStatus,
      max(PCQc)                       as PCQc,
      DocumentCurrency,
      Currency,
      max(PCCrtd)                     as PCCrtd,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      max(PCPcOgWip)                  as PCPcOgWip,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      max(PCPcOgVad)                  as PCPcOgVad,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      max(PCPcOgVom)                  as PCPcOgVom,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      max(PCPcOgMtOn)                 as PCPcOgMtOn,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      max(PCPcOgMtRec)                as PCPcOgMtRec,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      max(PCPcOgAdvPy)                as PCPcOgAdvPy,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      max(PCPcOgAdvRec)               as PCPcOgAdvRec,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      max(RETPC)                      as RETPC,
      max(RETTP)                      as RETTP,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      max(TAXPCT)                     as TAXPCT,
      max(PCCrTpl)                    as PCCrTpl,
      max(PCWrkCpm)                   as PCWrkCpm,
      max(PCAdvPayChq)                as PCAdvPayChq,      
      max(PCAdvPayBng)                as PCAdvPayBng,
      max(PCPaymenB2B)                as PCPaymenB2B,
      max(PCPaymenUrg)                as PCPaymenUrg,
      max(PaymentTermsConditionDesc)  as PaymentTermsConditionDesc
}
group by
  PurchaseOrder,
  PurchaseOrderItem,
  DocumentCurrency,
  Currency
