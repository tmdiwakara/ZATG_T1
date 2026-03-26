@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'VH for Valuation Report Status'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@ObjectModel.resultSet.sizeCategory: #XS
define view entity Z_I_PPM_VALURPTSTATUSVH
  as select from zppm_vrstatus
{
      @ObjectModel.text.element: [ 'Descr' ]
  key cast( vr_status as abap.char(2)) as Status,
      descr                            as Descr

}
