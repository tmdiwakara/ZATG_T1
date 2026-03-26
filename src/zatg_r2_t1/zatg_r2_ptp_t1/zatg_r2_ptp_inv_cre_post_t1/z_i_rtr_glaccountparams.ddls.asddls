@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS view for GL Accounts'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_RTR_GLAccountParams as select from Z_R_CA_PARAMETER
{

   PropertyVal1 as WHTAccount,
   PropertyVal2 as MarkupAccount
}

where RicefID = 'RTR-E0006'
and ActionCode = 'GLACC'
and PropSeq = '0001'; //AR
