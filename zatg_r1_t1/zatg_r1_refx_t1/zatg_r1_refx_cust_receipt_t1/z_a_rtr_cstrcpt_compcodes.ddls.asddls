/*-----------------------------------------------------------*
*Association Parameter for PDF Fetch Service Deep Entity-----*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Tharindu Jayawardana (TM6847)  |  20250602  | DS4K901387----*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/

@EndUserText.label: 'CompanyCodes Parameter from CustReceipt'
define abstract entity z_a_rtr_cstrcpt_compcodes
{
  key CompanyCode         : bukrs;

  Form           : association to parent z_a_rtr_cst_rcpt_formin;
}
