@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Item Count'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType.serviceQuality: #C
@ObjectModel.usageType.dataClass: #MIXED
@ObjectModel.usageType.sizeCategory: #L

define view entity Z_I_PTP_INCITEM_COUNT
  as select from Z_I_PTP_DAMAGEINCIDENTITEM
{
  key IncidentID,
      count( distinct ItemNo) as ItemCount
}
group by
  IncidentID
