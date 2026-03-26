/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_A_PTP_STO_EXCEL -------------------------------------------*
*CDS Description : STO Excel Template Structure -------------------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*A.A. Vidura                        |  20251021     | DS4K905788        --*
*Description : Excel template structure matching STO upload template ----*
*------------------------------------------------------------------------*/
@EndUserText.label: 'STO Excel Template Structure'
define abstract entity Z_A_PTP_STO_EXCEL
{
  @EndUserText.label: 'Serial Number'
  serial_number           : ebelp;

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
}
