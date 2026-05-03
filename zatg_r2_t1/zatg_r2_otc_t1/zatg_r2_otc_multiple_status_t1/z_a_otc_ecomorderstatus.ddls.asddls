/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_A_OTC_SALESDOCTATUS----------------------------------------*
*CDS Description : Abstract View for Ecom Order Status-------------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Yasitha Lokunarangoda (TM6875)     |  20250827     | DS4K904091       --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@EndUserText.label: 'Abstract View for Ecom Order Status'
define abstract entity Z_A_OTC_ECOMORDERSTATUS
{
  SDDocumentCategory : vbtyp;
  SDDocumentType     : auart;
  EcomOrder          : bstkd;
  ReturnEcomOrder    : bstkd;
  ShipmentID         : abap.char(35);
  StatusCode         : abap.char(50);
  TrackingNumber     : abap.char(30);
  TrackLink          : abap.char(255);
  ShipLink           : abap.char(255);
  TaxDocument        : abap.char(10);
  InvoiceType        : abap.char(5);
  ReturnCarrier      : abap.char(20);
  PickupAttempts     : abap.int4;
  Longitude          : abap.char(40);
  Latitude           : abap.char(40);
  ShippingStatus     : abap.char(30);
  EventType          : abap.char(30);
  BoundaryApp        : abap.char(30);
}
