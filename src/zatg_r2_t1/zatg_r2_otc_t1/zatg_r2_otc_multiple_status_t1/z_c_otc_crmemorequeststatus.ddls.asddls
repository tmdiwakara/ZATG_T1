/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_C_OTC_CRMEMOREQUESTSTATUS----------------------------------*
*CDS Description : Consumption View for Credit Memo Request Status-------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Yasitha Lokunarangoda (TM6875)     |  20250827     | DS4K904091       --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Cosumption View for Cr. Memo Req Status'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}
define root view entity Z_C_OTC_CRMEMOREQUESTSTATUS
  provider contract transactional_query
  as projection on Z_R_OTC_CRMEMOREQUESTSTATUS
{
  key     SDDocument,
  key     SDDocumentItem,
          SDDocumentCategory,
          SDDocumentType,
          SalesDocument,
          EcomOrder,
          ReturnEcomOrder,
          ShipmentID,
          StatusCode,
          DeliveryDocument,
          TrackingNumber,
          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_OTC_OUTBDEL_CALCULATE'
  virtual TrackLink        : abap.char(255),
          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_OTC_OUTBDEL_CALCULATE'
  virtual MagentoTrackLink : abap.char(255),
          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_OTC_OUTBDEL_CALCULATE'
  virtual MagentoShipLink  : abap.char(255),
          PickupAttempts,
          ReturnCarrier,
          SDDocumentRejectionStatus,
          EventType,
          BoundaryApp
}
