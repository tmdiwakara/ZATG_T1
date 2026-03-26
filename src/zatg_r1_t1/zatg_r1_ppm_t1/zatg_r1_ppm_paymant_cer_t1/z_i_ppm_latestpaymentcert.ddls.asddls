/*-----------------------------------------------------------*
*CDS :CDS view for Latest Payment Certificate ---------------*
*------------------------------------------------------------*
*CDS Name : Z_I_PPM_LatestPaymentCert -----------------------*
*CDS Description :Consumption View Sub Con Payment Cert------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Vidura Amarakoon (TM6532)  |  20250601  | DS4K901950--------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS view for Previous Payment Certificate'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PPM_LatestPaymentCert
  as select from Z_R_PPM_PAYMENTCERTIFICATE as CERT

  association to Z_R_PPM_PAYMENTCERTIFICATE as _PaymentCertificate on  $projection.Project           = _PaymentCertificate.Project
                                                                   and $projection.WBSElement        = _PaymentCertificate.WBSElement
                                                                   and $projection.PurchaseOrder     = _PaymentCertificate.PurchaseOrder
                                                                   and $projection.PurchaseOrderItem = _PaymentCertificate.PurchaseOrderItem
                                                                   and $projection.LatestPC = _PaymentCertificate.PCNumber

{
  CERT.PurchaseOrder,
  CERT.PurchaseOrderItem,
  CERT.WBSElement,
  CERT.Project,
  max(CERT.PCNumber) as LatestPC,
 
  _PaymentCertificate
}

where CERT.PCStatus <> '5'

group by
  //CERT.PCNumber,
  CERT.PurchaseOrder,
  CERT.PurchaseOrderItem,
  CERT.WBSElement,
  CERT.Project
