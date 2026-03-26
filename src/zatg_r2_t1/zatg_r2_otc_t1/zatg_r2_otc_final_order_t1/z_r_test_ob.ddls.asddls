@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'TEST OB'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_R_TEST_OB
  as select distinct from Z_I_OTC_OUTBDELIVERY as DelvDoc
  association [0..1] to Z_I_OTC_FEDELTYPEMAP as _map_fareye_delPriority on _map_fareye_delPriority.DeliveryPriority = $projection.DeliveryPriorityStr


{
  key DeliveryDocument,
  DelvDoc.DeliveryPriorityStr,
  _map_fareye_delPriority.DeliveryPriority as dp,
  _map_fareye_delPriority.BOUNDARYAPPVALUE2 as StartTime,
  _map_fareye_delPriority.BOUNDARYAPPVALUE3 as EndTime,
  _map_fareye_delPriority.Boundaryappvalue1 as ServiceType
}
