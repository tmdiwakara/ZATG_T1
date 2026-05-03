/*&--------------------------------------------------------------------------*
*& Interface - Create & Update of Contract from Salesforce to S4             *
*&---------------------------------------------------------------------------*
*& Title        :  Abstract Entity  for response - Contract                  *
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
@EndUserText.label: 'Abstract View for Contract Response'
define abstract entity Z_A_REFX_CONTRACT_OUT
  
{
   key SAPContractID   : abap.char(13); 
     SyncStatus            : abap.char(30);
     SyncFailCode           : abap.char(6);
     SyncFailedDetail      : abap.char(255); 
    
}
