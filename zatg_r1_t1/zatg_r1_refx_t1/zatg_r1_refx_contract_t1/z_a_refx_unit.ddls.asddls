/*&---------------------------------------------------------------------------*
*& Interface - Create & Update of Contract Offer from Salesforce to S4       *
*&---------------------------------------------------------------------------*
*& Title        :  Abstract Entity  for Unit - Contract Offer                *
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
@EndUserText.label: 'Abstract View for Unit'
define abstract entity Z_A_REFX_UNIT
{
key SAPUnitID : abap.char(22); 
   _ContractOffer : association to parent Z_A_REFX_CONTRACTOFFER;
    
}
