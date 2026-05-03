@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Damage WF Resolutions'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType.serviceQuality: #C
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
@ObjectModel.usageType.sizeCategory: #L

define root view entity Z_C_PTP_DAMAGEWFRESOLUTION
  provider contract transactional_query
  as projection on Z_R_PTP_DAMAGEWFRESOLUTION
{
  key Resolution,
      ResolutionDesc,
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
