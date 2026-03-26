@EndUserText.label: 'Damage WF Delegate User'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType.serviceQuality: #C
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
@ObjectModel.usageType.sizeCategory: #L

define root view entity Z_C_PTP_DAMAGEWFDELEGATEUSER
  provider contract transactional_query
  as projection on Z_R_PTP_DAMAGEWFDELEGATEUSER
{
  key WfType,
  key WfUrole,
      @ObjectModel.text.element: [ 'ResponsiblePersonName' ]
  key ResponsiblePerson,
      ResponsiblePersonName,
      @ObjectModel.text.element: [ 'DelegatedPersonName' ]
      DelegatedPerson,
      DelegatedPersonName,
      ValidFrom,
      ValidTo,
      @ObjectModel.text.element: [ 'CreatedbyName' ]
      Createdby,
      CreatedbyName,
      Createdat,
      @ObjectModel.text.element: [ 'Lastchangedby' ]
      Lastchangedby,
      LastchangedbyName,
      Lastchangedat
}
