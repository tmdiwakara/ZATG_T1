@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Damage WF Type'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType.serviceQuality: #C
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
@ObjectModel.usageType.sizeCategory: #M

define root view entity Z_C_PTP_DAMAGEWFTYPE
  provider contract transactional_query
  as projection on Z_R_PTP_DAMAGEWFTYPE
{
  key WFType,
      WFTypeDesc,
      Inactive,
      @ObjectModel.text.element: [ 'CreatedbyName' ]
      Createdby,
      CreatedbyName,
      Createdat,
      @ObjectModel.text.element: [ 'LastchangedbyName' ]
      Lastchangedby,
      LastchangedbyName,
      Lastchangedat
}
