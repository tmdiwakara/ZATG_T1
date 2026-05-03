/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_A_OTC_CASE_DEL_STATUS-----------------------------------------*
*CDS Description : Abstract Entity for update CaseID---------------------*
*------------------------------------------------------------------------*
*Created/Changed by         | ----Date------| Change#/Transport--*
*Karthik M (TM6382)         |  20250826     | DS4K903901
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@EndUserText.label: 'Abstract Entity for to update CaseId'
define abstract entity Z_A_OTC_CASE_DEL_STATUS
{
     Deliveryno : abap.char(10);
     CaseId     : abap.char(20);

}
