/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_I_DELIVERYVH           ------------------------------------*
*CDS Description : Search Help for Delviery                  ------------*
*RICEF ID : EWM-F0079 - Print Commercial Invoice                         *
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Jayasri Suresh (TM6529)            |  20251007     | DS4K905207       --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
//GENERATED:003:GlBfhyJl7jU{rt6Qk9cfW0
@AbapCatalog.sqlViewName: 'ZIDELVVH'
@AbapCatalog.compiler.compareFilter: true

@ObjectModel.dataCategory: #VALUE_HELP
@ObjectModel.representativeKey: 'DeliveryDocument'

@ObjectModel.usageType.dataClass: #MIXED
@ObjectModel.usageType.serviceQuality: #X
@ObjectModel.usageType.sizeCategory: #L

@AccessControl.authorizationCheck: #CHECK

@ClientHandling.algorithm: #SESSION_VARIABLE

@Metadata.ignorePropagatedAnnotations: true

@EndUserText.label: 'Delivery Document'

@Search.searchable: true
@Consumption.ranked: true

@ObjectModel.supportedCapabilities: [ #VALUE_HELP_PROVIDER, #SEARCHABLE_ENTITY ]

define view Z_I_DELIVERYVH
  as select from I_DeliveryDocument
{

      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Search.ranking: #HIGH
  key DeliveryDocument,

      @Consumption.hidden: true
      ShippingPoint
}
where
  SDDocumentCategory = 'J'
