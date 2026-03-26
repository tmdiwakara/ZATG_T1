/*&--------------------------------------------------------------------------*
*& Interface - Post Refund confirmation from Frontend (Magento & SFCC)       *
*&---------------------------------------------------------------------------*
*& Title        :  Abstract Entity  for Post Refund Payment                  *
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
@EndUserText.label: 'Abstract View for Post refund Payment'
define abstract entity Z_A_OTC_POST_REFUND_PAYMENT

{
  key PaymentType                : abap.char(13);
  key CardType                   : abap.char(15);
      AMBER_ID                   : abap.char(300);
      PAYMENT_INSTRUMENT_ID      : abap.char(300);
      C_TRANSACTIONID            : abap.char(300);
      MASKED_ACCOUNT_NUMBER      : abap.char(300);
      AUTHORIZATION_CODE         : abap.char(300);
      CARD_TOKEN                 : abap.char(300);
      CREDIT_CARD_TOKEN          : abap.char(300);
      NUMBER_LAST_DIGITS         : abap.char(300);
      MASKED_NUMBER              : abap.char(300);
      STORE_CREDIT_ID            : abap.char(300);
      C_PAYPALPAYERID            : abap.char(300);
      C_AUTHORIZATION_CODE       : abap.char(300);
      C_QWIKCILVERGIFTCARDNUMBER : abap.char(300);
      _PostRefund                : association to parent Z_A_OTC_POST_REFUND;
}
