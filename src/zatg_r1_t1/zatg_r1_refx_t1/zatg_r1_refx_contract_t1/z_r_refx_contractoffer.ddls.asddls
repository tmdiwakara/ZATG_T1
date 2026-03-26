/*&--------------------------------------------------------------------------*
*& Interface - Create & Update of Contract Offer from Salesforce to S4       *
*&---------------------------------------------------------------------------*
*& Title        :  Root View  for Condition - Contract Offer                 *
*& Item Ref     :  REFX_RE-IB-I0005                                          *
*& Date         :  12/06/2025                                                *
*& Author       :  Madhavi Kuruppu/TM6383                                    *
*&---------------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                           *
*&---------------------------------------------------------------------------*
*& Date         Programmer         Request #            Description          *
*&---------------------------------------------------------------------------*
*&12/06/2025    Madhavi Kuruppu    DS4K901761     Initial Development        *
*&---------------------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'root view for contract offer'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}


define root view entity Z_R_REFX_CONTRACTOFFER as select from Z_I_Contract_Offer
{
   key  InternalKeyofREObject   
}
