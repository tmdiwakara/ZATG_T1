@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consmption View for transfer Product'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
    }
define root view entity Z_C_RETSO_TRAN_PRODUCT
  provider contract transactional_query
  as projection on Z_R_RETSO_TRAN_PRODUCT
{
  key PurchasingDocument
}
