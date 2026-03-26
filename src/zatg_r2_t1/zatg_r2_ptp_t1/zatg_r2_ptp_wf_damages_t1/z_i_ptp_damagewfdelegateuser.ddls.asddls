@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Damage WF Delegate User'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #C,
    sizeCategory: #M,
    dataClass: #TRANSACTIONAL
}
define view entity Z_I_PTP_DAMAGEWFDELEGATEUSER
  as select from zptp_dmg_wf_dele
  association [0..*] to Z_CA_I_USERVH       as _User         on _User.PersonFullName is not initial
  association [0..1] to I_BusinessUserBasic as _BusinessUser on $projection.ResponsiblePerson = _BusinessUser.UserID
{
  key wf_type                                                      as WfType,
  key wf_urole                                                     as WfUrole,
  key responsible_person                                           as ResponsiblePerson,
      _User[1:UserID=$projection.responsibleperson].PersonFullName as ResponsiblePersonName,
      delegated_person                                             as DelegatedPerson,
      _User[1:UserID=$projection.DelegatedPerson].PersonFullName   as DelegatedPersonName,
      valid_from                                                   as ValidFrom,
      vlaid_to                                                     as ValidTo,
      createdby                                                    as Createdby,
      _User[1:UserID=$projection.Createdby].PersonFullName         as CreatedbyName,
      createdat                                                    as Createdat,
      lastchangedby                                                as Lastchangedby,
      _User[1:UserID=$projection.Lastchangedby].PersonFullName     as LastchangedbyName,
      lastchangedat                                                as Lastchangedat
}
