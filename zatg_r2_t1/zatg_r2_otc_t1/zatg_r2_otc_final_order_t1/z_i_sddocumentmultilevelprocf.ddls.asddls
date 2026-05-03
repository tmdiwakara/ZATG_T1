/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_I_SDDOCUMENTMULTILEVELPROCF       -------------------------*
*CDS Description : Document Flow View           -------------------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Thushara Samaradiwakara (TM6389)   |  20250324     | DS4K901108       --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Document Flow'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_SDDOCUMENTMULTILEVELPROCF
  as select from I_SDDocumentMultiLevelProcFlow
{
  key DocRelationshipUUID,
      PrecedingDocument,
      PrecedingDocumentItem,
      PrecedingDocumentCategory,
      SubsequentDocument,
      SubsequentDocumentItem,
      SubsequentDocumentCategory,
      ProcessFlowLevel,
      CreationDate,
      CreationTime,
      LastChangeDate,
      @DefaultAggregation: #SUM
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      QuantityInBaseUnit,
      RefQuantityInOrdQtyUnitAsFloat,
      RefQuantityInBaseUnitAsFloat,
      BaseUnit,
      OrderQuantityUnit,
      SDFulfillmentCalculationRule,
      @DefaultAggregation: #SUM
      @Semantics.amount.currencyCode: 'StatisticsCurrency'
      NetAmount,
      StatisticsCurrency,
      TransferOrderInWrhsMgmtIsConfd,
      WarehouseNumber,
      MaterialDocumentYear,
      BillingPlan,
      BillingPlanItem,
      /* Associations */
      _BaseUnit,
      _OrderQuantityUnit,
      _StatisticsCurrency
}
