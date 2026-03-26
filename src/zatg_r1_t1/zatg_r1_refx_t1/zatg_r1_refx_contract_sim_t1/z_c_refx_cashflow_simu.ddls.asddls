@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view for Cashflow Simulation'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_C_REFX_CASHFLOW_SIMU provider contract transactional_query as projection on Z_R_REFX_CASHFLOW_SIMU
{
    key     CompanyCode,
    key     ContractOfferNumber
}
