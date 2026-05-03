/*-------------------------------------------------------------------------*
*                       CDS-View Change Tracking                           *
*--------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_ORD_SEARCH_SHIPMENT------------------------------------*
*CDS Description : Shipment details for order search-----------------------*
*--------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport----*
*Yasitha Lokunarangoda (TM6875)     |  20251217     | DS4K908437       ----*
*Description : Initial Development ----------------------------------------*
*--------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Shipment details for order search'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_ORD_SEARCH_SHIPMENT
  as select from    I_SalesDocumentItem            as SalesDocumentItem
    inner join      I_SalesDocument                as SalesDocument                on SalesDocumentItem.SalesDocument = SalesDocument.SalesDocument
    left outer join I_SDDocumentMultiLevelProcFlow as SDDocumentMultiLevelProcFlow on  SDDocumentMultiLevelProcFlow.PrecedingDocument          = SalesDocument.SalesDocument
                                                                                   and SDDocumentMultiLevelProcFlow.PrecedingDocumentItem      = SalesDocumentItem.SalesDocumentItem
                                                                                   and SDDocumentMultiLevelProcFlow.PrecedingDocumentCategory  = 'C'
                                                                                   and SDDocumentMultiLevelProcFlow.SubsequentDocumentCategory = 'J'
    left outer join I_DeliveryDocument             as DeliveryDocument             on DeliveryDocument.DeliveryDocument = SDDocumentMultiLevelProcFlow.SubsequentDocument
    left outer join Z_I_OTC_FAREYE_LATEST          as FareyeLatest                 on DeliveryDocument.DeliveryDocument = FareyeLatest.DeliveryNo

  association [0..1] to I_Plant                     as _Plant    on  SalesDocumentItem.Plant = _Plant.Plant
  association [0..1] to Z_I_OTC_ORD_SEARCH_CUSTOMER as _Customer on  $projection.SalesDocument = _Customer.SalesDocument
  association [0..1] to Z_I_OTC_ORD_SEARCH_COND_AMT as _TaxTotal on  SalesDocument.SalesDocument         = _TaxTotal.SalesDocument
                                                                 and SalesDocumentItem.SalesDocumentItem = _TaxTotal.SalesDocumentItem
                                                                 and _TaxTotal.ConditionType             = 'MWSI'

{
  key SalesDocumentItem.SalesDocument,
  key SalesDocumentItem.ZZ1_SHIPMENTID_SDI                                                           as ShipmentID,
      cast('' as abap.char(40))                                                                      as ItemID,
      max(DeliveryDocument.OverallGoodsMovementStatus)                                               as OverallGoodsMovementStatus,
      sum(_TaxTotal.TotalConditionAmount)                                                            as AdjustedShippingTotalTax,
      max(SalesDocumentItem.ZZ1_IS_GIFT_SDI)                                                         as IsGift,
      cast( sum(SalesDocumentItem.TaxAmount) as abap.dec( 13, 2 ) )                                  as TaxTotal,
      cast( sum(SalesDocumentItem.NetAmount) as abap.dec( 15, 2 ) )                                  as ShipmentTotal,
      max(FareyeLatest.FareyeStatus)                                                                 as FareyeStatus,
      max(SalesDocumentItem.DeliveryPriority)                                                        as DeliveryPriority,
      max(SalesDocumentItem.ZZ1_DELTIME_SDI)                                                         as DeliveryTime,
      case max(_Plant.PlantCategory)
      when 'A' then 'S'
      when 'B' then 'W' end                                                                          as LocationType,
      case max(SalesDocument.CustomerPOType)
      when 'ZE01' then 'C'
      when 'ZE02' then 'C'
      when 'ZE03' then 'C'
      when 'ZE07' then 'S' end                                                                       as ShippingType,
      case max(SalesDocument.CustomerPOType) when 'ZE03' then 'X' end                                as StorePickupEnabled,
      max(SalesDocument.OverallTotalDeliveryStatus)                                                  as OverallTotalDeliveryStatus,
      max(SalesDocument._Partner[1: PartnerFunction = 'WE']._OrgNamePostalAddress.CityName)          as CityName,
      max(SalesDocument._Partner[1: PartnerFunction = 'WE']._OrgNamePostalAddress.DistrictName)      as DistrictName,
      max(SalesDocument._Partner[1: PartnerFunction = 'WE']._OrgNamePostalAddress.StreetName)        as StreetName,
      max(_Customer.InternationalPhoneNumber)                                                        as InternationalPhoneNumber,
      max(_Customer.EmailAddress)                                                                    as EmailAddress,
      max(SalesDocument._Partner[1: PartnerFunction = 'WE']._OrgNamePostalAddress.StreetPrefixName1) as StreetPrefixName1,
      max(SalesDocument._Partner[1: PartnerFunction = 'WE']._OrgNamePostalAddress.AddresseeName1)    as Name1,
      max(SalesDocument._Partner[1: PartnerFunction = 'WE']._OrgNamePostalAddress.AddresseeName2)    as Name2,
      max(SalesDocument._Partner[1: PartnerFunction = 'WE']._OrgNamePostalAddress.AddresseeName3)    as Name3,
      max(SalesDocument._Partner[1: PartnerFunction = 'WE']._OrgNamePostalAddress.AddresseeName4)    as Name4,
      max(SalesDocument._Partner[1: PartnerFunction = 'WE']._OrgNamePostalAddress.Country)           as Country,
      max(SalesDocumentItem.Plant)                                                                   as Plant
}
group by
  SalesDocumentItem.SalesDocument,
  SalesDocumentItem.ZZ1_SHIPMENTID_SDI
