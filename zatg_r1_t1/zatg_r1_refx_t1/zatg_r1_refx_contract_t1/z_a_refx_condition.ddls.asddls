/*&---------------------------------------------------------------------------*
*& Interface - Create & Update of Contract Offer from Salesforce to S4       *
*&---------------------------------------------------------------------------*
*& Title        :  Abstract Entity  for Condition - Contract Offer           *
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
@EndUserText.label: 'Abstract View for Condition'
define abstract entity Z_A_REFX_CONDITION
{
  key ConditionType       : abap.char(4);
      ConditionStart      : abap.dats(8);
      ConditionEnd        : abap.dats(8);
      Amount              : abap.dec(19,6 );
      Frequency           : abap.char(4);
      EsclationPercentage : abap.dec(7);
      EsclationFrequency  : abap.numc(15);
      EsclationAmount     : abap.dec(19);
      EsclationStart      : abap.dats(8);
      _ContractOffer      : association to parent Z_A_REFX_CONTRACTOFFER;
}
