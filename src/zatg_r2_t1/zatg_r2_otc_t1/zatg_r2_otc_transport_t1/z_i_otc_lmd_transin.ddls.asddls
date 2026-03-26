/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_LMD_TRANSIN                   -----------------------*
*CDS Description : Transport information Interface View      ------------*
*------------------------------------------------------------------------*
*Created/Changed by   | ----Date------| Change#/Transport              --*
*Deepthi G (TM6701)   |  10/09/2025   | DS4K904308                     --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'LMD Transport Information'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_LMD_TRANSIN 
  as select from zotc_lmd_transin
{
    key orderno             as OrderNumber,
    fullfilment_id          as FullfilmentID,
    ecom_orderno            as EcomOrderNo,
    salesdocument           as SalesDocument,
    transport_mode          as TransportMode,
    date_of_departure       as DateOfDeparture,
    date_of_arrival         as DateOfArrival,
    port_of_load            as PortOfLoad,
    original_load_port      as OriginalLoadPort,
    port_of_discharge       as PortOfDischarge,
    point_of_exit           as PointOfExit,
    destination_country     as DestinationCountry,
    shipping_bus_code       as ShippingBusCode,
    cargo_handler_code      as CargoHandlerCode,
    mode_of_transport       as ModeOfTransport,
    carrier_number          as CarrierNumber,
    carrier_reg_no          as CarrierRegNo,
    master_trans_docno      as MasterTransDocno,
    transport_docno         as TransportDocno,
    gross_weight_uom        as GrossWeightUom,
    @Semantics.quantity.unitOfMeasure : 'GrossWeightUom'
    gross_weight            as GrossWeight,
    net_weight_uom          as NetWeightUom,
    @Semantics.quantity.unitOfMeasure : 'NetWeightUom'
    net_weight              as NetWeight,
    number_of_packages      as NumberOfPackages,
    createdby               as Createdby,
    created_datetime        as CreatedDatetime
}
