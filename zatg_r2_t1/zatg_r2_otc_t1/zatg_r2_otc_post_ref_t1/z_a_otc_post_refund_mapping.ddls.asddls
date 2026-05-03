/*&--------------------------------------------------------------------------*
*& Interface - Post Refund confirmation from Frontend (Magento & SFCC)       *
*&---------------------------------------------------------------------------*
*& Title        :  Abstract Entity  for Post Refund   Mapping                *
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
@EndUserText.label: 'Abstract View for Post refund mapping'
define abstract entity Z_A_OTC_POST_REFUND_MAPPING

{
  TranscnFname : ztranscnfname;
  AsgRef       : abap.char(300);
  RefKey1      : abap.char(12);
  RefKey2      : abap.char(12);
  RefKey3      : abap.char(300);
  DocText      : abap.char(300);
  _GLMain      : association to parent Z_A_OTC_POST_REFUND_GL;



}
