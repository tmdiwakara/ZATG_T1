@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Delivery Status'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity z_i_otc_deliverystatus as select from zotcdelshipstatu
{
    key deliveryno as Deliveryno,
    key awbnumber as Awbnumber,
    key step_counter as StepCounter,
    order_number as OrderNumber,
    delivery_type as DeliveryType,
    event_code as EventCode,
    event_description as EventDescription,
    event_time as EventTime,
    complete_indicator as CompleteIndicator,
    pickup_attemp as PickupAttemp,
    latitude as Latitude,
    longitude as Longitude,
    delivery_receipt_date as DeliveryReceiptDate,
    driver_name as DriverName,
    driver_phone_number as DriverPhoneNumber,
    active as Active,
    delivery_hub as DeliveryHub,
    failure_reason as FailureReason,
    case_id as CaseID,
//BOC added as part of FSD ammenmend
    shipment_id as ShipmentID,
    ecomso_no as EcomsoNo,
    pod_indicator as PodIndicator,
    exit_to_dc as ExitToDc,
    event_time_local as EventTimeLocal,
//EOC added as part of FSD ammenmend 
    created_by as CreatedBy,
    created_at as CreatedAt
}
