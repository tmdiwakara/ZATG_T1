/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_I_RTR_SUPPLIER_SOA_L1--------------------------*
*CDS Description : ebstract view for paramter passing -------*
*------------------------------------------------------------*
*Created---------- | ----Date----|Change#/Transport ---------*
*Asiri M (TM6535)  |  20250620  | DS4K901930 ----------------*
*Description : form parameters  used for pass selected values*
* from WEB UI to back end behaviour class. should be --------*
* align with values of contrller.js of Fiori app-------------*
*------------------------------------------------------------*/
@EndUserText.label: 'Supplier form parameters'
define abstract entity Z_A_RTR_SUPPLIER_PARAMS

{
  CompanyCode    : bukrs;
  Supplier       : lifnr;
  WBSElement     : ps_s4_pspnr;
  WBSElement2    : char8;
  DocumentNumber : belnr_d;
  FiscalYear     : gjahr;

  Form           : association to parent Z_A_RTR_SUPPLIER_FORMIN;

}
