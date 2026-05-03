/*&--------------------------------------------------------------------------*
*& Interface - Post Refund confirmation from Frontend (Magento & SFCC)       *
*&---------------------------------------------------------------------------*
*& Title        :  Abstract Entity  for Post Refund  GL                      *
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
@EndUserText.label: 'Abstract View for Post refund GL'
define abstract entity Z_A_OTC_POST_REFUND_GL
  
{
      PaymentType     : abap.char(20);
      CardType        : abap.char(30);   
      GLAccount       : abap.char(10);
      Mapping         : composition [1..*] of Z_A_OTC_POST_REFUND_MAPPING;
     _PostRefundOut      : association to parent Z_A_OTC_POST_REFUND_OUT;
}
