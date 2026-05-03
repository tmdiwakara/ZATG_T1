@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'E-Commerce Order Cancel LOG'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #C,
    sizeCategory: #L,
    dataClass: #MIXED
}
define root view entity Z_C_OTC_ECOMCANCELLOG
  provider contract transactional_query
  as projection on Z_R_OTC_ECOMCANCELLOG
{
  key LogId,
  key CancelReference,
      Severity,
      SeverityLong,
      LogDescription,
      CreatedBy,
      CreatedDate,
      LastChangedBy,
      LastChangedAt,
      LocalLastChangedAt
}
