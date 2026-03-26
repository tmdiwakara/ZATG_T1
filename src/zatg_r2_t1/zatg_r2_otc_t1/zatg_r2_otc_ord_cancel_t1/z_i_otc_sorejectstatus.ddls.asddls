@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'SO rejection reason related CDS'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_SOREJECTSTATUS
  as select from I_SalesDocumentItem as item
    inner join   Z_I_CA_PARAMETER as param on  param.RicefID      = 'OTC-E0020'
                                           and param.ActionCode   = 'REJECT_REASON'
                                           and ( param.PropName1    = 'FC' or param.PropName1    = 'RO' )
                                           and param.PropertyVal1 = item.SalesDocumentRjcnReason
{
  key item.SalesDocument,
  key item.SalesDocumentItem,
      item.SalesDocumentRjcnReason
}
