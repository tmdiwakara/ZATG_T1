@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Parameter Consumption View'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #A,
    sizeCategory: #L,
    dataClass: #TRANSACTIONAL
}
define root view entity Z_C_CA_PARAMETER
  provider contract transactional_query
  as projection on Z_R_CA_PARAMETER
{
  key RicefID,
  key ActionCode,
  key PropSeq,
      PropName1,
      PropertyVal1,
      PropertyDesc1,
      PropName2,
      PropertyVal2,
      PropertyDesc2,
      PropName3,
      PropertyVal3,
      PropertyDesc3,
      PropName4,
      PropertyVal4,
      PropertyDesc4,
      PropName5,
      PropertyVal5,
      PropertyDesc5,
      PropertyData,
      ParaComment,
      Owner,
      CreatedBy,
      CreatedAt,
      LastChangedBy,
      LastChangedAt
}
