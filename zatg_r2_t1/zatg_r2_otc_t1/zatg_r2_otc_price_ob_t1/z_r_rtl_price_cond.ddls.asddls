/*&--------------------------------------------------------------------------*
*& Interface - Price Outbound from S4 to Kiehl's                             *
*&---------------------------------------------------------------------------*
*& Title        :  Root View for Sales Price Cond Custom Event               *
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
@EndUserText.label: 'root view for sales price cond reocrd'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_R_RTL_PRICE_COND as select from I_SlsPrcgConditionRecord as a
{
    key a.ConditionRecord,   
    a.ConditionTable,    
    a.ConditionType,
    a.ConditionValidityEndDate,
    a.ConditionValidityStartDate,  
    a.ConditionRateAmount,
    a.ConditionCurrency,  
    a.ConditionQuantityUnit       
}
