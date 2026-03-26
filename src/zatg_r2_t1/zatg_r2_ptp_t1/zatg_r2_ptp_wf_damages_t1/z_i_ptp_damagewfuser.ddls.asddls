@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Damage WF User'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType.serviceQuality: #D
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
@ObjectModel.usageType.sizeCategory: #L

define view entity Z_I_PTP_DAMAGEWFUSER
  as select from zptp_dmg_wf_user
  association [0..*] to Z_CA_I_USERVH       as _User         on _User.PersonFullName is not initial
  association [0..1] to I_BusinessUserBasic as _BusinessUser on $projection.ResponsiblePerson = _BusinessUser.UserID
{
  key wf_type                                                      as WFType,
  key wf_urole                                                     as WFUserRole,
  key responsible_person                                           as ResponsiblePerson,
      manager                                                      as Manager,
      _User[1:UserID=$projection.responsibleperson].PersonFullName as ResponsiblePersonName,
      _User[1:UserID=$projection.Manager].PersonFullName           as ManagerName,
      _BusinessUser._WorkplaceAddress.DefaultEmailAddress          as RespPersonEmail,
      wf_user                                                      as WFUser,
      createdby                                                    as Createdby,
      _User[1:UserID=$projection.Createdby].PersonFullName         as CreatedbyName,
      createdat                                                    as Createdat,
      lastchangedby                                                as Lastchangedby,
      _User[1:UserID=$projection.Lastchangedby].PersonFullName     as LastchangedbyName,
      lastchangedat                                                as Lastchangedat
}
