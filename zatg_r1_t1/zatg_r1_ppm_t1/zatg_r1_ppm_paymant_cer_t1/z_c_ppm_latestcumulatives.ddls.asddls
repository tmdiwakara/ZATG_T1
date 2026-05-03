/*-----------------------------------------------------------*
*CDS-Consumption view for Latest cumulatives-----------------*
*------------------------------------------------------------*
*CDS Name : Z_C_PPM_LatestCumulatives -----------------------*
*CDS Description : Consumption view for Latest cumulatives---*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Vidura Amarakoon (TM6532)  |  20250601  | DS4K901950--------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS view for Latest cumulatives'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_C_PPM_LatestCumulatives
  as select from Z_R_PPM_PAYMENTCERTIFICATE as Cert

  association to Z_R_PPM_PAYMENTCERTIFICATE as _PaymentCertificate on  $projection.Project           = _PaymentCertificate.Project
                                                                   and $projection.WBSElement        = _PaymentCertificate.WBSElement
                                                                   and $projection.PurchaseOrder     = _PaymentCertificate.PurchaseOrder
                                                                   and $projection.PurchaseOrderItem = _PaymentCertificate.PurchaseOrderItem
                                                                   //and $projection.pcnumber          = _PaymentCertificate.PCNumber

{
  key Cert.PurchaseOrder,
  key Cert.PurchaseOrderItem,
  key Cert.WBSElement,
  key Cert.Project,
  //key Cert.PCNumber,
  Cert.DocumentCurrency,
  
  // Cumulative Previous Model initialized
  @Semantics.amount.currencyCode: 'Documentcurrency'
  cast (sum(Cert.PCWipAm ) as abap.curr( 13, 2 )) as PCPcMWi ,
  @Semantics.amount.currencyCode: 'Documentcurrency'
  cast (sum(Cert.PCVarAd1 ) as abap.curr( 13, 2 )) as PCPCmVAd ,
  @Semantics.amount.currencyCode: 'Documentcurrency'
  cast (sum(Cert.PCVaRom1 ) as abap.curr( 13, 2 )) as PCPCmVOm ,
  @Semantics.amount.currencyCode: 'Documentcurrency'
  cast (sum(Cert.PCMatOns ) as abap.curr( 13, 2 )) as PCPCmMtOn ,
   @Semantics.amount.currencyCode: 'Documentcurrency'
  cast (sum(Cert.PCMatRec ) as abap.curr( 13, 2 )) as PCPCmMtRec ,
  @Semantics.amount.currencyCode: 'Documentcurrency'
  cast (sum(Cert.PCTotComp ) as abap.curr( 13, 2 )) as PCPCmTotComp ,
  @Semantics.amount.currencyCode: 'Documentcurrency'
  cast (sum(Cert.PCAdvPym ) as abap.curr( 13, 2 )) as PCPCmAdvPy ,
  @Semantics.amount.currencyCode: 'Documentcurrency'
  cast (sum(Cert.PCAdvPymRec ) as abap.curr( 13, 2 )) as PCPCmAdvRec ,
   @Semantics.amount.currencyCode: 'Documentcurrency'
  cast (sum(Cert.PCLessRet ) as abap.curr( 13, 2 )) as PCPCmRetHld ,
  @Semantics.amount.currencyCode: 'Documentcurrency'
  cast (sum(Cert.PCRevRet ) as abap.curr( 13, 2 )) as PCPCmRetRel ,
  @Semantics.amount.currencyCode: 'Documentcurrency'
  cast (sum(Cert.PCContDed ) as abap.curr( 13, 2 )) as PCPCmContDed ,
  @Semantics.amount.currencyCode: 'Documentcurrency'
  cast (sum(Cert.PCNetCer ) as abap.curr( 13, 2 )) as PCPCmNetCer ,
   @Semantics.amount.currencyCode: 'Documentcurrency'
  cast (sum(Cert.PCTax ) as abap.curr( 13, 2 )) as PCPCmVat ,
  @Semantics.amount.currencyCode: 'Documentcurrency'
  cast (sum(Cert.PCTotPay ) as abap.curr( 13, 2 )) as PCPCmTotPay ,
  
  
  // Current Model initialized
  @Semantics.amount.currencyCode: 'Documentcurrency'
  cast (sum(Cert.PCWipAm ) as abap.curr( 13, 2 )) as PCCdWipAm ,
  @Semantics.amount.currencyCode: 'Documentcurrency'
  cast (sum(Cert.PCVarAd1 ) as abap.curr( 13, 2 )) as PCCdVarAd1 ,
  @Semantics.amount.currencyCode: 'Documentcurrency'
  cast (sum(Cert.PCVaRom1 ) as abap.curr( 13, 2 )) as PCCdVarOm1 ,
  @Semantics.amount.currencyCode: 'Documentcurrency'
  cast (sum(Cert.PCMatOns ) as abap.curr( 13, 2 )) as PCCdmatOns ,
   @Semantics.amount.currencyCode: 'Documentcurrency'
  cast (sum(Cert.PCMatRec ) as abap.curr( 13, 2 )) as PCCdMatRec ,
  @Semantics.amount.currencyCode: 'Documentcurrency'
  cast (sum(Cert.PCTotComp ) as abap.curr( 13, 2 )) as PCCdTotComp ,
  @Semantics.amount.currencyCode: 'Documentcurrency'
  cast (sum(Cert.PCAdvPym ) as abap.curr( 13, 2 )) as PCCdAdvPym ,
  @Semantics.amount.currencyCode: 'Documentcurrency'
  cast (sum(Cert.PCAdvPymRec ) as abap.curr( 13, 2 )) as PCCdAdvPymRec ,
   @Semantics.amount.currencyCode: 'Documentcurrency'
  cast (sum(Cert.PCLessRet ) as abap.curr( 13, 2 )) as PCCdLessRet ,
  @Semantics.amount.currencyCode: 'Documentcurrency'
  cast (sum(Cert.PCRevRet ) as abap.curr( 13, 2 )) as PCCdRevRet ,
  @Semantics.amount.currencyCode: 'Documentcurrency'
  cast (sum(Cert.PCContDed ) as abap.curr( 13, 2 )) as PCCdContDed ,
  @Semantics.amount.currencyCode: 'Documentcurrency'
  cast (sum(Cert.PCNetCer ) as abap.curr( 13, 2 )) as PCCdNetCer ,
   @Semantics.amount.currencyCode: 'Documentcurrency'
  cast (sum(Cert.PCTax ) as abap.curr( 13, 2 )) as PCCdTax ,
  @Semantics.amount.currencyCode: 'Documentcurrency'
  cast (sum(Cert.PCTotPay ) as abap.curr( 13, 2 )) as PCCdTotPay ,


  _PaymentCertificate
}

where Cert.PCStatus <> '5'

group by
  //Cert.PCNumber,
  Cert.PurchaseOrder,
  Cert.PurchaseOrderItem,
  Cert.WBSElement,
  Cert.Project,
  Cert.DocumentCurrency
