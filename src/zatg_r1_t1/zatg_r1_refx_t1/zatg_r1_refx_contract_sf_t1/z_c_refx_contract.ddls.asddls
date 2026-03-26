/*&--------------------------------------------------------------------------*
*& Interface - Create & Update of Contract from Salesforce to S4             *
*&---------------------------------------------------------------------------*
*& Title        :  Consumption View  for Contract                            *
*& Item Ref     :  REFX_RE-IB-I0007                                          *
*& Date         :  24/06/2025                                                *
*& Author       :  Madhavi Kuruppu/TM6383                                    *
*&---------------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                           *
*&---------------------------------------------------------------------------*
*& Date         Programmer         Request #            Description          *
*&---------------------------------------------------------------------------*
*&24/06/2025    Madhavi Kuruppu    DS4K902106     Initial Development        *
*&---------------------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view for contract'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_C_REFX_CONTRACT provider contract transactional_query  as projection on Z_R_REFX_CONTRACT

{
    
    key Intreno
}

