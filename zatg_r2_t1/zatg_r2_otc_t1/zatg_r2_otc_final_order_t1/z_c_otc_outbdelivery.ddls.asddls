/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_C_OTC_OUTBDELIVERY                        -----------------*
*CDS Description : Delivery Document Consumption View        ------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Thushara Samaradiwakara (TM6389)   |  20250317     | DS4K901108       --*
*Description : Initial Development --------------------------------------*
*Madhavi Kuruppu (TM6383) | 2025-08-07 | DS4K901108 | For OTC-IB-I0012---*
*------------------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Delivery Document Consumption View'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}
define root view entity Z_C_OTC_OUTBDELIVERY
  provider contract transactional_query
  as projection on Z_R_OTC_OUTBDELIVERY
{
  key     DeliveryDocument,
          SDDocumentCategory,
          DeliveryDocumentType,
          Supplier,
          CreatedByUser,
          CreationDate,
          CreationTime,
          LastChangedByUser,
          LastChangeDate,
          TransactionCurrency,
          IncotermsClassification,
          Warehouse,
          DeliveryDate,
          CustomerGroup,
          OverallGoodsMovementStatus,
          SalesOrganization,
          SubsequentDocument,
          //PrecedingDocument, //@t Records Duplicates 20-Mar-2025
          //SalesDocument, //@t Records Duplicates 20-Mar-2025
          //SalesDocumentCondition, //@t Records Duplicates 20-Mar-2025
          PricingDocument,

          CompanyCode,

          @DefaultAggregation:#NONE
          @Semantics.amount.currencyCode: 'TransactionCurrency'
          CODAmount,
          @DefaultAggregation:#NONE
          @Semantics.amount.currencyCode: 'TransactionCurrency'
          InvoiceAmount,
          NoOfPackages,
          CustomRetReason,
          EcomRefNo,
          EcomOrdDT,
          CustomMode,
          //CustomInvocieNo, // this is incorrect records getting duplicate @ThusharaS
          //CustomInvocieDate, // this is incorrect records getting duplicate @ThusharaS
          CustomOrderMode,
          CustomCancellationReason,
          CustomTotalNoOfInvoicePages,
          CustomInvoiceType,
          CustomItemLocation,
          SalesOrder,
          CustomRetOrderMode,
          HeaderWeightUnit,
          CustomDisValue,
          CustomGoodsConditions,
          PaymentTerm,
          DeliverySlot,
          //StartTime, // this is incorrect records getting duplicate @ThusharaS
          //EndTime, // this is incorrect records getting duplicate @ThusharaS
          AgreedDeliveryTime,
          TextElementText,
          BusinessPartnerNames,
          BusinessPartnerNamesxl,
          StreetName,
          Country,
          CorrespondenceLanguage,
          StreetPrefixName1,
          AdditionalStreetPrefixName,
          Region,
          CityName,
          MobileNumber,
          StreetSuffixName1,
          AdditionalStreetSuffixName,
          EmailAddress,
          POBox,
          VATRegistration,
          Description,
          HeaderGrossWeight,
          HeaderVolume,
          NonQuantity,
          ProductCode,
          DeliveryType,
          //shipmentType, // this is incorrect records getting duplicate @ThusharaS
          DateLine,

          CustomReverseAWB,
          // AdditionalCustomerGroup1, // this is incorrect records getting duplicate @ThusharaS
          //DeliveryPriority1, // this is incorrect records getting duplicate @ThusharaS
          //Servicetype, // this is incorrect records getting duplicate @ThusharaS
          // Start of Changes by TM6906 - Rajat
          @Consumption.filter.hidden: true
          SalesDocument,
          VbapSalesOrder,
          //VbapSalesOrderItem, // this is incorrect records getting duplicate @ThusharaS
          //SalesDocumentItem,
          // End of Changes by TM6906 - Rajat

          //Start of OTC-OB-I0037-Delivery Confirmation (Email) - SFMC
          BusinessPartnerName1,
          BusinessPartnerName2,
          SiteLanguage,
          //DigiLocation, // this is incorrect records getting duplicate @ThusharaS
          InvoiceLink,
          //End of OTC-OB-I0037-Delivery Confirmation (Email) - SFMC

          // Start of OTC-IB-I0012-SMS Integration with SFMC
          RecipientName,
          DestinationAddressLong,
          ContactKey,
          CustomerIDNT,
          MobileNumberSP,
          AWBNumber,
          ETA,
          WorkerName,
          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_OTC_OUTBDEL_CALCULATE'
  virtual TrackLink        : abap.char(255),
          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_OTC_OUTBDEL_CALCULATE'
  virtual MagentoTrackLink : abap.char(255),
          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_OTC_OUTBDEL_CALCULATE'
  virtual MagentoShipLink  : abap.char(255),
          IsONFL,
          SiteLanguageReturn,
          SalesOrderType,
           @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_OTC_OUTBDEL_CALCULATE'
  virtual ShipmentIds  : abap.char(255),
          // End of OTC-IB-I0012-SMS Integration with SFMC

          // Start of OTC-OB-I0004 related new changes - 14-Aug-2025
          DeliveryPriority,
          NoOfPackets,
          VATRefundFlag,
          ProductType,
          StartTime,
          EndTime,
          ServiceType,
          IsCancelled,
          PurchaseOrderByCustomer,

          // End of OTC-OB-I0004 related new changes

          /* Associations */
          _Item,
          _Supplier,

          TransportDocNo,
          TransportProviderCode,
          ShipmentExit,
          _SalesDocumentItem,
          //_ValueAddedService, // this is incorrect - VbapSalesOrderItem @ThusharaS
          GatePass,
          TransportDocRetAWB,
          //TransportProviderCodeReturn, // this is incorrect records getting duplicate @ThusharaS
          ReferenceID,
          InvoiceNumber,
          //EcomOrgCode, // this is incorrect records getting duplicate @ThusharaS
          ReturnDeliveryItem,
          _ReturnOrder,
          StockDetails,
          BlockChain,
          CustomInvocieNo,
          CustomInvocieDate,
          CustomBrokerBusCode,
          CustomEcomBusCode,
          CustomExporterCode,
          CustomLogisticBusCode,
          DistributionChannel,
          CustomValueOfGoods,
          CustomOriginalValueOfGoods,
          ItemHS,
          TransportProviderCodeReturn,
          ReturnRequestNo,
          TaxDocumentURL,
          EcomRefno_2,
          FromCountry,
          //Boc for otc-ob-i0004
          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_OTC_SO_GET_COD_AMOUNT'
          virtual CODCurrency1 : zcurrency,         
          @DefaultAggregation:#NONE
          @Semantics.amount.currencyCode: 'CODCurrency1'
          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_OTC_SO_GET_COD_AMOUNT'
          virtual CODAmount1  : zamount,
          @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_OTC_SO_GET_COD_AMOUNT'
          virtual Paymenterm1  : abap.char(60),
          //Eoc for otc-ob-i0004
          fullfillmentID,
          SpecialInstructions

}
