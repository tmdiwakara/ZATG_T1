@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Damage WF User'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType.serviceQuality: #D
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
@ObjectModel.usageType.sizeCategory: #L

define root view entity Z_C_PTP_DAMAGEWFUSER
  provider contract transactional_query
  as projection on Z_R_PTP_DAMAGEWFUSER
{
  key WFType,
  key WFUserRole,
      @ObjectModel.text.element: [ 'ResponsiblePersonName' ]
  key ResponsiblePerson,
      ResponsiblePersonName,
      @ObjectModel.text.element: [ 'ManagerName' ]
      Manager,
      ManagerName,
      WFUser,
      @ObjectModel.text.element: [ 'CreatedbyName' ]
      Createdby,
      Createdat,
      @ObjectModel.text.element: [ 'LastchangedbyName' ]
      Lastchangedby,
      Lastchangedat,
      CreatedbyName,
      LastchangedbyName
}
