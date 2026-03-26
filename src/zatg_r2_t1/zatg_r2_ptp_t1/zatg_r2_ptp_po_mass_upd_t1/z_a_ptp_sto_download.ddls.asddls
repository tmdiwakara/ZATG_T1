/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_A_PTP_STO_DOWNLOAD ----------------------------------------*
*CDS Description : STO Download Parameter Entity ------------------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*A.A. Vidura                        |  20251021     | DS4K905788        --*
*Description : Parameters for STO template download filters -------------*
*------------------------------------------------------------------------*/
@EndUserText.label: 'STO Download Parameters'
@Metadata.allowExtensions: true
define abstract entity Z_A_PTP_STO_DOWNLOAD
{
  @EndUserText.label : 'Supplying Plant'
  supplying_plant         : werks_d;

  @EndUserText.label : 'Receiving Plant'
  receiving_plant         : werks_d;

  @EndUserText.label : 'Material'
  material                : matnr;

  @EndUserText.label : 'Purchasing Organization'
  purchasing_organization : ekorg;

  @EndUserText.label : 'Purchasing Group'
  purchasing_group        : ekgrp;

  @EndUserText.label : 'Document Type'
  document_type           : bsart;
}
