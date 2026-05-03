/*&--------------------------------------------------------------------------*
*& Interface - Price Outbound from S4 to Kiehl's                             *
*&---------------------------------------------------------------------------*
*& Title        :  Abstract View for Sales Price Cond Custom Event Payload   *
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
@EndUserText.label: 'Abstract View for Cond Record Payload'
define abstract entity Z_A_RTL_PRICE_COND_PAY_LOAD
  
{
  @Event.qualifiesEventType      : true 
  @Event.context.attribute       : 'xsapconditiontype' 
    ConditionType                : kschl;
    AffectedConditionRecords     : zcond_rec_number;
}
