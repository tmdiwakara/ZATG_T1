/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_I_RTR_SUPPLIER_SOA_L1--------------------------*
*CDS Description : Root absstract entity --------------------*
*------------------------------------------------------------*
*Created---------- | ----Date----|Change#/Transport ---------*
*Asiri M (TM6535)  |  20250620  | DS4K901930 ----------------*
*Description : Root abstract entity used in values passing---*
*------------------------------------------------------------*/

@EndUserText.label: 'Supplier form Input'
define root abstract entity Z_A_RTR_SUPPLIER_FORMIN

{
  key FormName : abap.char( 100 );

      FormData : composition [1..*] of Z_A_RTR_SUPPLIER_PARAMS;

}
