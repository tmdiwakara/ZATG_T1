@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'E-Commerce Order Cancel LOG'
@ObjectModel.usageType:{
    serviceQuality: #A,
    sizeCategory: #L,
    dataClass: #TRANSACTIONAL
}
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_R_OTC_ECOMCANCELLOG
  as select from Z_I_OTC_ECOMCANCELLOG
{
  key LogId,
  key CancelReference,
      Severity,
      SeverityLong,
      LogDescription,
      @Semantics.user.createdBy: true
      CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      CreatedDate,
      @Semantics.user.lastChangedBy: true
      LastChangedBy,
      @Semantics.systemDateTime.lastChangedAt: true
      LastChangedAt,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      LocalLastChangedAt
}
