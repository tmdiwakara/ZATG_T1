@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for  Z_R_RTR_DELIVERYPICKING'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_C_RTR_DELIVERYPICKING
  provider contract transactional_query
  as projection on Z_R_RTR_DELIVERYPICKING
{
  key DeliveryNumber,
  key ItemNumber,
      MaterialNumber,
      Ean11
}
