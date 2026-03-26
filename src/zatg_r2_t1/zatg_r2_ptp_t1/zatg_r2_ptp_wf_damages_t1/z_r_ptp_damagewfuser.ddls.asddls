@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Damage WF User'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType.serviceQuality: #D
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
@ObjectModel.usageType.sizeCategory: #L
define root view entity Z_R_PTP_DAMAGEWFUSER
  as select from Z_I_PTP_DAMAGEWFUSER
{
  key WFType,
  key WFUserRole,
  key ResponsiblePerson,
      ResponsiblePersonName,
      Manager,
      ManagerName,
      WFUser,
      @Semantics.user.createdBy: true
      Createdby,
      @Semantics.systemDateTime.createdAt: true
      Createdat,
      @Semantics.user.lastChangedBy: true
      Lastchangedby,
      @Semantics.systemDateTime.lastChangedAt: true
      Lastchangedat,
      CreatedbyName,
      LastchangedbyName
}
