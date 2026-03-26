/*&--------------------------------------------------------------------------*
*& Interface - Post Refund confirmation from Frontend (Magento & SFCC)       *
*&---------------------------------------------------------------------------*
*& Title        :  Root View  for Post Refund                                *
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
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'root view for post refund'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_R_OTC_POST_REFUND as select from I_SalesDocument
{
key SalesDocument
    
}
