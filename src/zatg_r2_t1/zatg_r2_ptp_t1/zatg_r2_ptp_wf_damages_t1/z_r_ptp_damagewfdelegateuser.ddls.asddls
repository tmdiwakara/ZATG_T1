@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Damage WF Delegate User'
@ObjectModel.usageType.serviceQuality: #C
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
@ObjectModel.usageType.sizeCategory: #L

define root view entity Z_R_PTP_DAMAGEWFDELEGATEUSER
  as select from Z_I_PTP_DAMAGEWFDELEGATEUSER
{
  key WfType,
  key WfUrole,
  key ResponsiblePerson,
      ResponsiblePersonName,
      DelegatedPerson,
      DelegatedPersonName,
      ValidFrom,
      ValidTo,
      @Semantics.user.createdBy: true
      Createdby,
      CreatedbyName,
      @Semantics.systemDateTime.createdAt: true
      Createdat,
      @Semantics.user.lastChangedBy: true
      Lastchangedby,
      LastchangedbyName,
      @Semantics.systemDateTime.lastChangedAt: true
      Lastchangedat
}
