@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help for Cheque Number'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_REFX_CHQNUM_VH 
    as select distinct from I_OperationalAcctgDocItem as DocItem
{
    @EndUserText.label: 'Cheque Number'
    key DocItem.AssignmentReference as ChequeNumber
}
where DocItem.SpecialGLCode = 'F' //Noted Item
  and DocItem.AssignmentReference is not null
  and DocItem.AssignmentReference <> ''
