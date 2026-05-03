/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_A_PTP_STO_RESULT                                           *
*CDS Description : STO Upload Action Result                              *
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*A.A. Vidura                        |  20251021     | DS4K905788        --*
*Description : Output entity for STO ProcessExcel action                 *
*------------------------------------------------------------------------*/
@EndUserText.label: 'STO Upload Result'
define abstract entity Z_A_PTP_STO_RESULT
{
  @EndUserText.label: 'Row Number'
  row_number        : abap.int4;

  @EndUserText.label: 'Serial Number'
  serial_number     : ebelp;

  @EndUserText.label: 'STO Number'
  sto_number        : ebeln;

  @EndUserText.label: 'STO Item'
  sto_item          : ebelp;

  @EndUserText.label: 'Document Type'
  document_type     : bsart;

  // ===== ALL EXCEL INPUT FIELDS (For Download/Correction/Re-upload) =====

  @EndUserText.label: 'Purchasing Organization'
  purchasing_organization : ekorg;

  @EndUserText.label: 'Purchasing Group'
  purchasing_group        : ekgrp;

  @EndUserText.label: 'Supplying Plant'
  supplying_plant         : werks_d;

  @EndUserText.label: 'Receiving Plant'
  receiving_plant         : werks_d;

  @EndUserText.label: 'Material'
  material                : matnr;

  @EndUserText.label: 'Quantity'
  quantity                : abap.dec(13,3);

  @EndUserText.label: 'Supplier Number'
  supplier_number         : abap.char(10);

  @EndUserText.label: 'Return STO'
  return_sto              : abap.char(1);

  // ===== RESULT FIELDS =====

  @EndUserText.label: 'Status'
  status            : abap.char(1);

  @EndUserText.label: 'Message Type'
  message_type      : abap.char(1);

  @EndUserText.label: 'Message'
  message           : abap.char(220);

  @EndUserText.label: 'Field Name'
  field_name        : abap.char(30);
}
