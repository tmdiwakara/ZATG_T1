/*&--------------------------------------------------------------------------*
*& Interface - Post Refund confirmation from Frontend (Magento & SFCC)       *
*&---------------------------------------------------------------------------*
*& Title        :  Abstract Entity  for Post Refund                          *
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

@EndUserText.label: 'Abstract View for Post refund conf'
define root abstract entity Z_A_OTC_POST_REFUND
{
  key CustomerOrderID : abap.char(16);
      SourceSystem    : abap.char(10);
      RMANumber       : abap.char(16);     
      CancellationId  : abap.char(16);   
      Payment         : composition [1..*] of Z_A_OTC_POST_REFUND_PAYMENT;
}
