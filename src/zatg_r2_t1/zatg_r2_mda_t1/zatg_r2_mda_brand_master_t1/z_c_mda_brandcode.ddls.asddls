@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View For Brand Code'
@Metadata.ignorePropagatedAnnotations: false
@ObjectModel.semanticKey: [ 'BrandCode' ]
@ObjectModel.usageType:{
serviceQuality: #A,
      sizeCategory : #M,
      dataClass: #CUSTOMIZING}
define root view entity Z_C_MDA_BrandCode 
provider contract transactional_query
  as projection on Z_R_MDA_BrandCode
{
    key BrandCode,
    key ChangeType,
    key BrandDesc,
    key Status,
    key StatusId
}
