@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Damage WF Trigger'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType.serviceQuality: #D
@ObjectModel.usageType.dataClass: #MIXED
@ObjectModel.usageType.sizeCategory: #L

define root view entity Z_C_PTP_DAMAGEWFTRIGGER
  provider contract transactional_query
  as projection on Z_R_PTP_DAMAGEWFTRIGGER
{
  key WFType,
      @ObjectModel.text.element: [ 'GoodsMovementReasonName' ]
  key DamageCode,
  key MovementType,
  key Plant,
  key StorageLocation,
      GoodsMovementReasonName,
      WFUser,
      @ObjectModel.text.element: [ 'ResponsiblePersonName' ]
      ResponsiblePerson,
      ResponsiblePersonName,
      ResponsiblePersonEmail,
      @ObjectModel.text.element: [ 'CreatedbyName' ]
      Createdby,
      CreatedbyName,
      Createdat,
      @ObjectModel.text.element: [ 'LastchangedbyName' ]
      Lastchangedby,
      LastchangedbyName,
      Lastchangedat
}
