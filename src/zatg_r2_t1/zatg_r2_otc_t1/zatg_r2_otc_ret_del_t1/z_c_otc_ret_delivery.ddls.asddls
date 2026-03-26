/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_C_OTC_RET_DELIVERY-----------------------------------------*
*CDS Description : Consumption view for Return Delivery---------------------*
*------------------------------------------------------------------------*
*Created/Changed by         | ----Date------| Change#/Transport--*
*Karthik M (TM6382)         |  20250702     | DS4K902348
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for Return Delivery'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #L,
    dataClass: #MIXED
}
define root view entity Z_C_OTC_RET_DELIVERY
  provider contract transactional_query
  as projection on Z_R_OTC_RET_DELIVERY
{
  key DeliveryDocument,
      SDDocumentCategory,
      DeliveryDocumentType,
      CreatedByUser,
      CreationTime,
      ecomrefno,
      ecomorddt,
      Dateline,
      CustomerGroup,
      CustomProductType,
      PaymentTerm,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      CustomInvoiceAmount,
      TransactionCurrency,
      CorrespondenceLanguage,
      BusinessPartner_sh,
      streetName,
      ADDITIONALSTREETPREFIXNAME1,
      ADDITIONALSTREETPREFIXNAME2,
      ADDITIONALSTREETSUFFIXNAME1,
      ADDITIONALSTREETSUFFIXNAME2,
      REGION,
      cityname,
      MobileNumber,
      EmailAddress,
      country,
      Customrawbno,
      CarrierCode,
      DeliveryDate,
      PickUpTask,
      CBJNo,
      IsCancelled,
      FarEyeIndicator,
      CustomProcessDefCode,
      CustomServiceType,
      CustomDeliveryType,
      CustomSuspendedQty,
      NoOfPackets,
      CodAmountReturns,
      RetStartTime,
      RetEndTime,
      HeaderGrossWeight,
      HeaderVolume,
      ReturnDeliverySlot,
      Description,
      FromRegion,
      /* Associations */
      _param,
      _partners,
      ProductType,
      retunawbno,
      reverseShipper,
      ForwardDelivery,
      FromCountry
      
}
