/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_A_RTR_CUST_COR_PARAMS--------------------------*
*CDS Description : Customer Correspondence form Parameters---*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Zuber Khan (TM6533) 20250408--------DS4K901387--------------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@EndUserText.label: 'Customer Correspondence form params'
define abstract entity z_a_rtr_cust_cor_params
{
  Correspondence : event_korr;
  CompanyCode    : bukrs;
  AccountType    : koart;
  AccountNumber  : konko;
  DocumentNumber : belnr_d;
  DocumentItem   : buzei;
  FiscalYear     : gjahr;
  PostingDate    : budat; //Added for PTP-OB-I0005 on 10/18/2025 by Zuber Khan

  Form           : association to parent Z_A_RTR_CUST_COR_FORMIN;
}
