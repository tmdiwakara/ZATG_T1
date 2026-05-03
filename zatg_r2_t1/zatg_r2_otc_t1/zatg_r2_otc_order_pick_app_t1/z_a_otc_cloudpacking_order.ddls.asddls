/*-------------------------------------------------------------------------*
*                       CDS-View Change Tracking                           *
*--------------------------------------------------------------------------*
*CDS Name : Z_A_OTC_CLOUDPACKING_ORDER-------------------------------------*
*CDS Description : Abstract view for Cloud Packing Order Event Output------*
*--------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport----*
*Yasitha Lokunarangoda (TM6875)     |  20251015     | DS4K905786       ----*
*Description : Initial Development ----------------------------------------*
*--------------------------------------------------------------------------*/
@EndUserText.label: 'Abstract view for Cloud Packing Event'
define abstract entity Z_A_OTC_CLOUDPACKING_ORDER
{
  SalesOrganization : vkorg;
  SalesDocumentType : auart;
  Event             : abap.char(50);
}
