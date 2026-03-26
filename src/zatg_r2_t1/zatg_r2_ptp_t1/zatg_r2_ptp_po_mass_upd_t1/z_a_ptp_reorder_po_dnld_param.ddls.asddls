/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_A_PTP_PO_DOWNLOAD                                          *
*CDS Description : PO Download Parameter Entity                          *
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*A.A. Vidura                        |  20251024     | DS4K905788        --*
*Description : Parameters for PO template download filters               *
*------------------------------------------------------------------------*/
@EndUserText.label: 'Re-Order PO Download Parameters'
@Metadata.allowExtensions: true
define abstract entity Z_A_PTP_REORDER_PO_DNLD_PARAM
{
  @EndUserText.label: 'Vendor'
  vendor                  : elifn;

  @EndUserText.label: 'Plant'
  plant                   : werks_d;

  @EndUserText.label: 'Material'
  material                : matnr;

  @EndUserText.label: 'Purchasing Organization'
  purchasing_organization : ekorg;

  @EndUserText.label: 'Purchasing Group'
  purchasing_group        : ekgrp;

  @EndUserText.label: 'Document Type'
  document_type           : bsart;

  @EndUserText.label: 'Company Code'
  company_code            : bukrs;
}
