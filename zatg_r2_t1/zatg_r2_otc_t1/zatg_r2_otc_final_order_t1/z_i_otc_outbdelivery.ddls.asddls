/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_OUTBDELIVERY                -------------------------*
*CDS Description : Delivery Document Baisc View -------------------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Thushara Samaradiwakara (TM6389)   |  20250227     | DS4K901108       --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_ALLOWED
@EndUserText.label: 'Delivery Document'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}
define view entity Z_I_OTC_OUTBDELIVERY
  as select distinct from I_DeliveryDocument
  association [1..*] to Z_I_SDDocPartners_T2 as _partners on  _partners.SDDocument = $projection.DeliveryDocument
  association [1..*] to Z_I_CA_PARAMETER     as _param    on  _param.ActionCode = 'DISPLAY'
                                                          and _param.RicefID    = 'OTC-OB-I0004'
  association [1..*] to Z_I_CA_PARAMETER     as _param8   on  _param8.ActionCode = 'DISPLAY'
                                                          and _param8.RicefID    = 'OTC-OB-I0008'
{
  key DeliveryDocument,
      SDDocumentCategory,
      DeliveryDocumentType,
      CreatedByUser,
      CreationDate,
      CreationTime,
      LastChangedByUser,
      LastChangeDate,
      ShippingPoint,
      SalesOrganization,
      SalesOffice,
      CompleteDeliveryIsDefined,
      OrderCombinationIsAllowed,
      DeliveryPriority,
      DeliveryBlockReason,
      Supplier,
      DeliveryDocumentBySupplier,
      DeliveryIsInPlant,
      ReceivingPlant,
      Warehouse,
      IsExportDelivery,
      OrderID,
      @DefaultAggregation: #SUM
      @Semantics.quantity.unitOfMeasure: 'HeaderWeightUnit'
      HeaderGrossWeight,
      @DefaultAggregation: #SUM
      @Semantics.quantity.unitOfMeasure: 'HeaderWeightUnit'
      HeaderNetWeight,
      HeaderWeightUnit,
      @DefaultAggregation: #SUM
      @Semantics.quantity.unitOfMeasure: 'HeaderVolumeUnit'
      HeaderVolume,
      HeaderVolumeUnit,
      IsDeliveryForSingleWarehouse,
      GoodsIssueOrReceiptSlipNumber,
      WarehouseGate,
      WarehouseStagingArea,
      MeansOfTransportRefMaterial,
      SpecialProcessingCode,
      ExternalIdentificationType,
      DeliveryVersion,
      PickedItemsLocation,
      DocumentDate,
      DelivCompGrpSts,
      PickingDate,
      PickingTime,
      TotalNumberOfPackage,
      LoadingPoint,
      LoadingDate,
      LoadingTime,
      BillOfLading,
      HandlingUnitInStock,
      ShipToParty,
      ShippingType,
      _partners._Product.FashionProdInformationField1   as shipmentType,
      DeliveryDate,
      DeliveryTime,
      ShippingCondition,
      ShipmentBlockReason,
      TransportationPlanningDate,
      TransportationPlanningTime,
      ProposedDeliveryRoute,
      ActualDeliveryRoute,
      RouteSchedule,
      PlannedGoodsIssueDate,
      GoodsIssueTime,
      ActualGoodsMovementDate,
      ActualGoodsMovementTime,
      IncotermsClassification,
      IncotermsTransferLocation,
      ExternalTransportSystem,
      TransportationGroup,
      MeansOfTransport,
      MeansOfTransportType,
      UnloadingPointName,
      ProofOfDeliveryDate,
      ConfirmationTime,
      FactoryCalendarByCustomer,
      ShippingLocationTimeZone,
      ReceivingLocationTimeZone,
      IntercompanyBillingDate,
      BillingDocumentDate,
      HeaderBillingBlockReason,
      InternalFinancialDocument,
      PaymentGuaranteeProcedure,
      DepreciationPercentage,
      NextShippingDate,
      CustomerCreditAccount,
      CentralCreditChkTechErrSts,
      @Aggregation.default: #SUM
      @Semantics.amount.currencyCode: 'ControllingAreaCurrency'
      ReleasedCreditAmount,
      ControllingAreaCurrency,
      CreditBlockReleaseDate,
      SoldToParty,
      CustomerGroup,
      SalesDistrict,
      TransactionCurrency,
      StatisticsCurrency,
      OverallIntcoBillingStatus,
      OverallSDProcessStatus,
      TotalBlockStatus,
      OverallDelivConfStatus,
      TransportationPlanningStatus,
      OverallPickingConfStatus,
      OverallPickingStatus,
      OverallPackingStatus,
      OverallWarehouseActivityStatus,
      DistrStatusByDecentralizedWrhs,
      OverallGoodsMovementStatus,
      OverallDelivReltdBillgStatus,
      OverallProofOfDeliveryStatus,
      HdrGeneralIncompletionStatus,
      HeaderDelivIncompletionStatus,
      HeaderPickgIncompletionStatus,
      HeaderPackingIncompletionSts,
      HdrGoodsMvtIncompletionStatus,
      HeaderBillgIncompletionStatus,
      OvrlItmGeneralIncompletionSts,
      OvrlItmPackingIncompletionSts,
      OvrlItmPickingIncompletionSts,
      OvrlItmDelivIncompletionSts,
      OvrlItmGdsMvtIncompletionSts,
      TotalCreditCheckStatus,
      FinDocCreditCheckStatus,
      PaytAuthsnCreditCheckSts,
      CentralCreditCheckStatus,
      ExprtInsurCreditCheckStatus,
      MaxDocValueCreditCheckStatus,
      PaymentTermCreditCheckStatus,
      ShippingGroupNumber,
      PricingDocument,
      SalesOrgForIntcoBilling,
      DistrChnlForIntcoBilling,
      DivisionForIntcoBilling,
      IntercompanyBillingType,
      FactoryCalendarForIntcoBilling,
      IntercompanyBillingCustomer,
      DeliveryDocumentCondition,
      @Aggregation.default: #SUM
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      TotalNetAmount,
      ReferenceDocumentNumber,
      DeletionIndicator,
      OverallChmlCmplncStatus,
      OverallDangerousGoodsStatus,
      OverallSafetyDataSheetStatus,
      OverallTrdCmplncEmbargoSts,
      OvrlTrdCmplncSnctndListChkSts,
      OvrlTrdCmplncLegalCtrlChkSts,
      IsCorrectionDelivery,
      ReadyForWarehouseExecStatus,
      DelivAdvncdShipgRcvgRlvnce,
      DelivIsQtyCrrtnAdvncShipgRcvg,
      EU_DeliveryARCStatus,
      IntcoExtActlTransfOfCtrlDteTme,
      IntcoExtPlndTransfOfCtrlDteTme,
      IntcoExtTransfOfCtrlDteTmeTmzn,
      IntcoIntActlTransfOfCtrlDteTme,
      IntcoIntPlndTransfOfCtrlDteTme,
      IntcoIntTransfOfCtrlDteTmeTmzn,
      LogisticsExecutionScenario,
      ltrim(cast(DeliveryPriority as abap.char(2)),'0') as DeliveryPriorityStr,

      /* Custom Fields */
      ZZ1_COD_AMT_DLH                                   as CODAmount,
      ZZ1_DELTYPE_DLH                                   as DeliveryType,
      ZZ1_DESCRIPTION_DLH                               as Description,
      ZZ1_END_TIME_DLH                                  as EndTime,
      ZZ1_INVOICE_AMT_DLH                               as InvoiceAmount,
      ZZ1_NO_PACKAGES_DLH                               as NoOfPackages,
      ZZ1_NON_SUS_QTY_DLH                               as NonQuantity,
      ZZ1_PRODEF_CODE_DLH                               as ProductCode,
      ZZ1_RET_REASON_DLH                                as ReturnReason,
      ZZ1_START_TIME_DLH                                as StartTime,
      ZZ1_RAWB_DLH                                      as CustomReverseAWB,
      ZZ1_AWB_DLH                                       as AWB,
      ZZ1_ETA_DLH                                       as ETA,
      ZZ1_WorkerName_DLH                                as WorkerName,

      /* Associations */
      _Item,
      //_Partner, //Do not use conversion exit PARVW for property PARTNERFUNCTION in entity I_SDDOCUMENTPARTNER.
      _Supplier,
      //_partners.Material, @t 20-Mar-2025 Records duplicate
      _partners,
      _param,
      _param8,
      _DeliveryDocumentType,
      ZZ1_RAWB_DLH                                      as RAWBNumber,
      IsBlockchainEnabled                               as BlockChain,
      ZZ1_FULLFILMENT_ID_DLH                            as fullfillmentID



}
