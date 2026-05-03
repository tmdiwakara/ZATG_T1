/*-----------------------------------------------------------*
*CDS : Consumption view for Previous Cumulatives ------------*
*------------------------------------------------------------*
*CDS Name : Z_C_PPM_PreviousCumulatives ---------------------*
*CDS Description :Consumption view for Previous Cumulatives--*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Vidura Amarakoon (TM6532)  |  20250601  | DS4K901950--------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS view for Previous Cumulatives'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_C_PPM_PreviousCumulatives
  as select from    Z_R_PPM_PAYMENTCERTIFICATE as Cert
    left outer join Z_R_PPM_PAYMENTCERTIFICATE as CertAll on  Cert.PurchaseOrder     =  CertAll.PurchaseOrder
                                                          and Cert.PurchaseOrderItem =  CertAll.PurchaseOrderItem
                                                          and Cert.WBSElement        =  CertAll.WBSElement
                                                          and Cert.Project           =  CertAll.Project
                                                          and Cert.PCNumber          >  CertAll.PCNumber
                                                          and CertAll.PCStatus       <> '5'

  association to Z_R_PPM_PAYMENTCERTIFICATE as _PaymentCertificate on  $projection.Project           = _PaymentCertificate.Project
                                                                   and $projection.WBSElement        = _PaymentCertificate.WBSElement
                                                                   and $projection.PurchaseOrder     = _PaymentCertificate.PurchaseOrder
                                                                   and $projection.PurchaseOrderItem = _PaymentCertificate.PurchaseOrderItem
                                                                   and $projection.PCNumber          = _PaymentCertificate.PCNumber

{
  key Cert.PurchaseOrder,
  key Cert.PurchaseOrderItem,
  key Cert.WBSElement,
  key Cert.Project,
  key Cert.PCNumber,
      Cert.DocumentCurrency,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      cast (sum(CertAll.PCWipAm ) as abap.curr( 13, 2 ))     as PCPcMWi,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      cast (sum(CertAll.PCVarAd1 ) as abap.curr( 13, 2 ))    as PCPCmVAd,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      cast (sum(CertAll.PCVaRom1 ) as abap.curr( 13, 2 ))    as PCPCmVOm,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      cast (sum(CertAll.PCMatOns ) as abap.curr( 13, 2 ))    as PCPCmMtOn,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      cast (sum(CertAll.PCMatRec ) as abap.curr( 13, 2 ))    as PCPCmMtRec,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      cast (sum(CertAll.PCTotComp ) as abap.curr( 13, 2 ))   as PCPCmTotComp,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      cast (sum(CertAll.PCAdvPym ) as abap.curr( 13, 2 ))    as PCPCmAdvPy,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      cast (sum(CertAll.PCAdvPymRec ) as abap.curr( 13, 2 )) as PCPCmAdvRec,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      cast (sum(CertAll.PCLessRet ) as abap.curr( 13, 2 ))   as PCPCmRetHld,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      cast (sum(CertAll.PCRevRet ) as abap.curr( 13, 2 ))    as PCPCmRetRel,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      cast (sum(CertAll.PCContDed ) as abap.curr( 13, 2 ))   as PCPCmContDed,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      cast (sum(CertAll.PCNetCer ) as abap.curr( 13, 2 ))    as PCPCmNetCer,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      cast (sum(CertAll.PCTax ) as abap.curr( 13, 2 ))       as PCPCmVat,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      cast (sum(CertAll.PCTotPay ) as abap.curr( 13, 2 ))    as PCPCmTotPay,

      _PaymentCertificate
}

group by
  Cert.PCNumber,
  Cert.PurchaseOrder,
  Cert.PurchaseOrderItem,
  Cert.WBSElement,
  Cert.Project,
  Cert.DocumentCurrency
