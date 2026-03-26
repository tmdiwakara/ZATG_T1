@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Get the Delivery Respective DSBC BP Code'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_DELIVERY_DCBC_BPCODE as 
  select distinct from I_DeliveryDocument as _likp
    inner join Z_I_DeliveryDocumentPartner as _vbpa
        on _likp.DeliveryDocument = _vbpa.DeliveryDocument
//    inner join I_Customer as _kna1
//        on _vbpa.Supplier = _kna1.Customer
    inner join Z_I_OTC_DCBC_CODES as _bpcode
        on _bpcode.Lfart = _likp.DeliveryDocumentType
        and _bpcode.CourierBp = _vbpa.Supplier
//       and 
{
    key _likp.DeliveryDocument,
    _likp.DeliveryDocumentType as DeliveryType,
    _vbpa.PartnerFunction as PartnerRole,
    _bpcode.CourierBp,
    _bpcode.BrokBscode,
    _bpcode.ExpoCode,
    _bpcode.EcomBscode,
    _bpcode.LospBscode,
    _bpcode.DebitCredit
}
where
    (_likp.SDDocumentCategory = 'J' and _vbpa.PartnerFunction = 'ZF' and  _bpcode.CourierBp is not initial )
    or
    (_likp.SDDocumentCategory = 'T' and _vbpa.PartnerFunction = 'ZR'  and _bpcode.CourierBp is not initial )
    
