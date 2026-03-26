/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_A_PTP_PURCHINFO_DOWNLOAD ----------------------------------*
*CDS Description : PIR Download Parameter Entity ------------------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*A.A. Vidura                        |  20251019     | DS4K905788        --*
*Description : Parameters for PIR template download filters -------------*
*------------------------------------------------------------------------*/
define abstract entity Z_A_PTP_PURCHINFO_DOWNLOAD
{
  @EndUserText.label : 'Variant Material'
  variant_material      : matnr;

  @EndUserText.label : 'Supplier'
  supplier              : lifnr;

  @EndUserText.label : 'Purchasing Organization'
  purchasing_organization : ekorg;

  @EndUserText.label : 'Purchasing Group'
  purchasing_group        : ekgrp;
}
