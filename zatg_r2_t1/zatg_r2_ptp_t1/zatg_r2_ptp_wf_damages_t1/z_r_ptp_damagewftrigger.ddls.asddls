@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Damage WF Trigger'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType.serviceQuality: #D
@ObjectModel.usageType.dataClass: #MIXED
@ObjectModel.usageType.sizeCategory: #L

define root view entity Z_R_PTP_DAMAGEWFTRIGGER
  as select from Z_I_PTP_DAMAGEWFTRIGGER
  association [0..*] to Z_CA_I_USERVH                 as _User         on  _User.PersonFullName is not initial
  association [0..*] to I_BusinessUserBasic           as _BusinessUser on  _BusinessUser.PersonFullName is not initial
  association [1]    to I_GoodsMovementReasonCodeText as _DamageCode   on  $projection.DamageCode   = _DamageCode.GoodsMovementReasonCode
                                                                       and $projection.MovementType = _DamageCode.GoodsMovementType
                                                                       and _DamageCode.Language     = $session.system_language
{
  key WFType,
  key DamageCode,
  key MovementType,
  key Plant,
  key StorageLocation,
      _DamageCode.GoodsMovementReasonName,
      WFUser,
      ResponsiblePerson,
      _User[1:UserID=$projection.ResponsiblePerson].PersonFullName                                as ResponsiblePersonName,
      _BusinessUser[1:UserID=$projection.ResponsiblePerson]._WorkplaceAddress.DefaultEmailAddress as ResponsiblePersonEmail,
      @Semantics.user.createdBy: true
      Createdby,
      _User[1:UserID=$projection.createdby].PersonFullName                                        as CreatedbyName,
      @Semantics.systemDateTime.createdAt: true
      Createdat,
      @Semantics.user.lastChangedBy: true
      Lastchangedby,
      _User[1:UserID=$projection.Lastchangedby].PersonFullName                                    as LastchangedbyName,
      @Semantics.systemDateTime.lastChangedAt: true
      Lastchangedat
}
