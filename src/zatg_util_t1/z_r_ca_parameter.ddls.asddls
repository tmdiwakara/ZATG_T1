@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Parameter Root View'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #A,
    sizeCategory: #L,
    dataClass: #TRANSACTIONAL
}
define root view entity Z_R_CA_PARAMETER
  as select from Z_I_CA_PARAMETER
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

      @Semantics.user.createdBy: true
      Owner,
      @Semantics.user.createdBy: true
      CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      CreatedAt,
      @Semantics.user.lastChangedBy: true
      LastChangedBy,
      @Semantics.systemDateTime.lastChangedAt: true
      LastChangedAt,

      // Transport Management
      cast( '' as sxco_transport)                as TransportRequestID,
      cast( 'X' as abap_boolean preserving type) as HideTransport

}
