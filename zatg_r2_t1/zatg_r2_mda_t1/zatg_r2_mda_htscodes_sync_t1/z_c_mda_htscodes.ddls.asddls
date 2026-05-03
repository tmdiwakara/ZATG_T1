@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
@EndUserText.label: 'Projection View for Z_R_MDA_HTSCODES'
@ObjectModel.semanticKey: [ 'HtsCode', 'HtsDesc', 'CreatedAt', 'UpdatedAt' ]
@ObjectModel.usageType:{dataClass: #MASTER,serviceQuality: #X,sizeCategory: #S}
define root view entity Z_C_MDA_HTSCODES
  provider contract transactional_query
  as projection on Z_R_MDA_HTSCODES
{
  key HTSCode,
      HTSDesc,
      CreatedAt,
      UpdatedAt
}
