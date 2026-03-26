/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_A_PTP_MAT_RESULT ------------------------------------------*
*CDS Description : Material Update - Upload Result (Shared) -------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*A.A. Vidura                        |  20251031     | DS4K905788        --*
*Description : Shared abstract entity for all upload action results -----*
*------------------------------------------------------------------------*/
@EndUserText.label: 'Material Update - Upload Result (Shared)'
define abstract entity Z_A_PTP_MAT_RESULT
{
  @EndUserText.label: 'Row Number'
  row_number   : abap.int4;
  
  @EndUserText.label: 'Material'
  material       : matnr;
  
  @EndUserText.label: 'Size'
  material_size  : abap.char(40);
  
  @EndUserText.label: 'Size Description'
  size_desc      : abap.char(70);
  
  @EndUserText.label: 'Color'
  material_color : abap.char(40);
  
  @EndUserText.label: 'Color Description'
  color_desc     : abap.char(70);
  
  @EndUserText.label: 'Status'
  status         : bapi_mtype;
  
  @EndUserText.label: 'Message Type'
  message_type : bapi_mtype;
  
  @EndUserText.label: 'Message'
  message      : abap.string;
  
  @EndUserText.label: 'Field Name'
  field_name   : abap.string;
}
