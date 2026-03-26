/*&--------------------------------------------------------------------------*
*& Interface - Post Refund confirmation from Frontend (Magento & SFCC)       *
*&---------------------------------------------------------------------------*
*& Title        :  Abstract Entity  for Post Refund  Output                  *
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

@EndUserText.label: 'Abstract View for Post refund output'
define root abstract entity Z_A_OTC_POST_REFUND_OUT
{
  key CompanyCode     : abap.char(4);
      ProfitCenter    : abap.char(10);
      DigitalLocation : abap.char(4);
      isDuplicate     : abap.char(1);
      isInValid       : abap.char(1);
      CustomerCode    : abap.char(10);
      TaxCode         : abap.char(2);
      TaxAmount       : abap.dec( 23);
      TaxBaseAmount   : abap.dec( 23);
      GL              : composition [1..*] of Z_A_OTC_POST_REFUND_GL;
}
