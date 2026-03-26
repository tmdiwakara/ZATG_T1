/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_CE_RTR_CUST_STMNT------------------------------*
*CDS Description : Customer Correspondence Form Input--------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Zuber Khan (TM6533) 20250408--------DS4K901387--------------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@EndUserText.label: 'Display SLG Logs'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_PTP_COMM_INV_DISPLAY_LOG'
@ObjectModel.semanticKey: [ 'Invoice' ]
@ObjectModel.usageType:{
serviceQuality: #A,
      sizeCategory : #M,
      dataClass: #CUSTOMIZING}

define custom entity Z_CE_RTR_DISPLAY_LOG
  with parameters
    Invoice      : belnr_d,
    Filename     : bapi_msg,
    Status       : bapi_msg,
    Error        : bapi_msg,
    CreationDate : datum,
    CreationTime : uzeit,
    CreatedBy    : usnam
{
  key Invoice : belnr_d;
}
