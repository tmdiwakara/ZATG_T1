/*&---------------------------------------------------------------------------*
*& Interface - Create & Update of Contract from Salesforce to S4             *
*&---------------------------------------------------------------------------*
*& Title        :  Abstract Entity  for Condition - Contract                 *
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
@EndUserText.label: 'Abstract View for Condition'
define abstract entity Z_A_REFX_CONTRACT_CONDITION
 
{
    key ConditionType       : abap.char(4);
      ConditionStart      : abap.dats(8);
      ConditionEnd        : abap.dats(8);
      Amount              : abap.dec(19,6 );
      Frequency           : abap.char(4);
   
      _Contract      : association to parent Z_A_REFX_CONTRACT;
    
}
