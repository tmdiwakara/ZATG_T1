@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'SearchHelp for the DeliveryDocumentType'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_DeliveryDocumentTyp_VH
  as select from I_DeliveryDocumentType     as _lfart
    inner join   I_DeliveryDocumentTypeText as _text on  _text.DeliveryDocumentType = _lfart.DeliveryDocumentType
                                                     and _text.Language             = $session.system_language
{
  key _lfart.DeliveryDocumentType,
      _text.DeliveryDocumentTypeName

}
where
     _lfart.SDDocumentCategory = 'T'
  or _lfart.SDDocumentCategory = 'J'
