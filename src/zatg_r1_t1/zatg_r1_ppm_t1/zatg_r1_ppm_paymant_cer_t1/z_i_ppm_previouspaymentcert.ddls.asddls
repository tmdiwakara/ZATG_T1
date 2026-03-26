/*-----------------------------------------------------------*
*CDS : CDS view for Previous Payment Certificate ------------*
*------------------------------------------------------------*
*CDS Name : Z_I_PPM_PCTypeVH --------------------------------*
*CDS Description : CDS view for Previous Payment Certificate *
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
    dataClass: #TRANSACTIONAL
}
define view entity Z_I_PPM_PreviousPaymentCert
  as select from Z_R_PPM_PAYMENTCERTIFICATE as Cert
    left outer join   Z_R_PPM_PAYMENTCERTIFICATE as CertAll on 1 = 1

  association to Z_R_PPM_PAYMENTCERTIFICATE as _PaymentCertificate on  $projection.Project           = _PaymentCertificate.Project
                                                                   and $projection.WBSElement        = _PaymentCertificate.WBSElement
                                                                   and $projection.PurchaseOrder     = _PaymentCertificate.PurchaseOrder
                                                                   and $projection.PurchaseOrderItem = _PaymentCertificate.PurchaseOrderItem
                                                                   and $projection.PCNumber          = _PaymentCertificate.PCNumber

{
  Cert.PurchaseOrder,
  Cert.PurchaseOrderItem,
  Cert.WBSElement,
  Cert.Project,
  Cert.PCNumber,
  max(CertAll.PCNumber) as PreviousPC,

  _PaymentCertificate
}
where
      Cert.PCNumber          > CertAll.PCNumber
  and Cert.PurchaseOrder     = CertAll.PurchaseOrder
  and Cert.PurchaseOrderItem = CertAll.PurchaseOrderItem
  and Cert.WBSElement        = CertAll.WBSElement
  and Cert.Project           = CertAll.Project

group by
  Cert.PCNumber,
  Cert.PurchaseOrder,
  Cert.PurchaseOrderItem,
  Cert.WBSElement,
  Cert.Project
