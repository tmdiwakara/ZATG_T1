@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: '${ddl_source_description}'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_R_RTR_DELIVERYPICKING
  as select from I_DeliveryDocumentItem as deliItem
{
  key deliItem.DeliveryDocument           as DeliveryNumber,
  key deliItem.DeliveryDocumentItem       as ItemNumber,
      deliItem.Material                   as MaterialNumber,
      deliItem.InternationalArticleNumber as Ean11
}
