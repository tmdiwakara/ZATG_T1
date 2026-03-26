/*&--------------------------------------------------------------------------*
*& Interface - Post Refund confirmation from Frontend (Magento & SFCC)       *
*&---------------------------------------------------------------------------*
*& Title        :  Consumption View for Post Refund                          *
*& Item Ref     :  OTC-IB-I0038                                              *
*& Date         :  18/09/2025                                                *
*& Author       :  Madhavi Kuruppu/TM6383                                    *
*&---------------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                           *
*&---------------------------------------------------------------------------*
*& Date         Programmer         Request #            Description          *
*&---------------------------------------------------------------------------*
*&18/06/2025    Madhavi Kuruppu     DS4K904822     Initial Development       *
*&---------------------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'consumption view for post refund'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_C_OTC_POST_REFUND provider contract transactional_query  as projection on Z_R_OTC_POST_REFUND

{
    key SalesDocument
  
}
