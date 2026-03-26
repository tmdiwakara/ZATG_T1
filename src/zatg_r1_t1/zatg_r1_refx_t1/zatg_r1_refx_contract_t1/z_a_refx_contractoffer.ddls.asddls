/*&---------------------------------------------------------------------------*
*& Interface - Create & Update of Contract Offer from Salesforce to S4       *
*&---------------------------------------------------------------------------*
*& Title        :  Abstract Entity  for Contract Offer                       *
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
@EndUserText.label: 'Abstract View for Contract Offer'
define root abstract entity Z_A_REFX_CONTRACTOFFER
{
  key OfferID               : abap.char(13);//OFID  
      ContractType          : abap.char(4);
      CompanyCode           : abap.char(4);
      SFOfferId             : abap.char(15);  
      ContractStatus        : abap.char(30);  
      ContractDescription   : abap.char(60);//XOF
      ContractStartDate     : abap.dats(8);//OFCNBEG
      ContractEndDate       : abap.dats(8);//OFCNENDABS
      SAPPartnerNumber      : abap.char(10);
      SAPPartnerRole        : abap.char(6);
      ContractVersion       : abap.char(16);
      OldSFOfferId          : abap.char(15);
      
      
      Condition             : composition [1..*] of Z_A_REFX_CONDITION;
      Unit                  : composition [1..*] of Z_A_REFX_UNIT;
}
