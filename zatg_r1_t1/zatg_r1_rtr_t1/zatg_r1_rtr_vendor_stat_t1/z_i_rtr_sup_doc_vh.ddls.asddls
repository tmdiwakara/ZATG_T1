@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value help for Document Number'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_RTR_SUP_DOC_VH
  as select distinct from Z_R_RTR_SUPPLIER_SOA_L4
{
      @EndUserText.label: 'Document Number'
      @Consumption.filter.hidden: true
  key DocumentNumber
}
