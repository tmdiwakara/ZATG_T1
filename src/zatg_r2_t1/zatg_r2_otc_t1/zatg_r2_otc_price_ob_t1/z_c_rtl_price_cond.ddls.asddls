/*&--------------------------------------------------------------------------*
*& Interface - Price Outbound from S4 to Kiehl's                             *
*&---------------------------------------------------------------------------*
*& Title        :  Consumption View for Sales Price Cond Custom Event        *
*& Item Ref     :  RTL-OB-I0017                                              *
*& Date         :  09/07/2025                                                *
*& Author       :  Madhavi Kuruppu/TM6383                                    *
*&---------------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                           *
*&---------------------------------------------------------------------------*
*& Date         Programmer         Request #            Description          *
*&---------------------------------------------------------------------------*
*&09/07/2025    Madhavi Kuruppu    DS4K902237     Initial Development        *
*&------------------------------------------------------------------------ --*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consump. view for sales price cond recd'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_C_RTL_PRICE_COND provider contract transactional_query
  as projection on Z_R_RTL_PRICE_COND

{
    key ConditionRecord,
    ConditionTable,
    ConditionType,
    ConditionValidityEndDate,
    ConditionValidityStartDate,
    ConditionRateAmount,
    ConditionCurrency,
    ConditionQuantityUnit
 
   
}
