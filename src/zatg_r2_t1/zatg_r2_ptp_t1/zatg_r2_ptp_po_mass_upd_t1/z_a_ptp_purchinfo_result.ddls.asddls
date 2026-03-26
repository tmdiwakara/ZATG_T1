/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_A_PTP_PURCHINFO_RESULT                                     *
*CDS Description : PIR Upload Action Result                              *
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*A.A. Vidura                        |  20251019     | DS4K905788        --*
*Description : Output entity for PIR ProcessExcel action                 *
*------------------------------------------------------------------------*/
@EndUserText.label: 'Purchase Info Record Upload Result'
define abstract entity Z_A_PTP_PURCHINFO_RESULT
{
  @EndUserText.label: 'Row Number'
  row_number        : abap.int4;

  @EndUserText.label: 'Purchasing Info Record'
  purchasing_info_record : infnr;

  @EndUserText.label: 'Supplier'
  supplier          : lifnr;

  @EndUserText.label: 'Material'
  material          : matnr;

  @EndUserText.label: 'Status'
  status            : abap.char(1);

  @EndUserText.label: 'Message Type'
  message_type      : abap.char(1);

  @EndUserText.label: 'Message'
  message           : abap.char(220);

  @EndUserText.label: 'Field Name'
  field_name        : abap.char(30);
}
