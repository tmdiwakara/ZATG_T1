@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root view for Cashflow Simulation'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}

define root view entity Z_R_REFX_CASHFLOW_SIMU as select from Z_I_Contract_Offer

{
  key CompanyCode,
  key ContractOfferNumber
}
