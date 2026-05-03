@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Damage WF Resolutions'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType.serviceQuality: #C
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
@ObjectModel.usageType.sizeCategory: #L

define root view entity Z_R_PTP_DAMAGEWFRESOLUTION
  as select from Z_I_PTP_DAMAGEWFRESOLUTION
  association [0..*] to Z_CA_I_USERVH as _User on _User.PersonFullName is not initial
{
  key Resolution,
      ResolutionDesc,
      Inactive,
      @Semantics.user.createdBy: true
      Createdby,
      _User[1:UserID=$projection.createdby].PersonFullName     as CreatedbyName,
      @Semantics.systemDateTime.createdAt: true
      Createdat,
      @Semantics.user.lastChangedBy: true
      Lastchangedby,
      _User[1:UserID=$projection.Lastchangedby].PersonFullName as LastchangedbyName,
      @Semantics.systemDateTime.lastChangedAt: true
      Lastchangedat
}
