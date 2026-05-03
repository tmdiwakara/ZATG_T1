/*-------------------------------------------------------------------------*
*                       CDS-View Change Tracking                           *
*--------------------------------------------------------------------------*
*CDS Name : Z_R_OTC_CLOUDPACKING_ECOMORDER---------------------------------*
*CDS Description : Root view for Ecom Order details for Cloud Packing App--*
*--------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport----*
*Yasitha Lokunarangoda (TM6875)     |  20251015     | DS4K905786       ----*
*Description : Initial Development ----------------------------------------*
*--------------------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root view for Ecom Order details for Cloud Packing App'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #L,
    dataClass: #MIXED
}
define root view entity Z_R_OTC_CLOUDPACKING_ECOMORDER
  as select distinct from I_SalesDocument                as SalesDocument
    inner join            Z_I_CA_PARAMETER               as Parameter                    on  Parameter.RicefID      = 'OTC-OB-I0050'
                                                                                         and Parameter.ActionCode   = 'DISPLAY'
                                                                                         and Parameter.PropName1    = 'SALES_ORG'
                                                                                         and Parameter.PropertyVal1 = SalesDocument.SalesOrganization
                                                                                         and Parameter.PropName2    = 'ORDER_TYPE'
                                                                                         and Parameter.PropertyVal2 = SalesDocument.SalesDocumentType
    inner join            I_SDDocumentMultiLevelProcFlow as SDDocumentMultiLevelProcFlow on  SDDocumentMultiLevelProcFlow.PrecedingDocument          = SalesDocument.SalesDocument
                                                                                         and SDDocumentMultiLevelProcFlow.PrecedingDocumentCategory  = 'C'
                                                                                         and SDDocumentMultiLevelProcFlow.SubsequentDocumentCategory = 'J'
    inner join            I_DeliveryDocument             as DeliveryDocument             on DeliveryDocument.DeliveryDocument = SDDocumentMultiLevelProcFlow.SubsequentDocument

  association [0..1] to Z_I_OTC_CLOUDPACKING_SOITEM    as _SalesDocumentItem    on  _SalesDocumentItem.SalesDocument    = $projection.SalesDocument
                                                                                and _SalesDocumentItem.DeliveryDocument = $projection.DeliveryDocument
  association [0..*] to Z_I_OTC_CLOUDPACKING_DELITEM   as _DeliveryDocumentItem on  _DeliveryDocumentItem.DeliveryDocument = DeliveryDocument.DeliveryDocument
  association [0..1] to Z_I_OTC_SALESDOC_CACNEL_STATUS as _SalesDocCancelStatus on  _SalesDocCancelStatus.SalesDocument    = SalesDocument.SalesDocument
                                                                                and _SalesDocCancelStatus.DeliveryDocument = $projection.DeliveryDocument
  association [0..1] to Z_I_OTC_TAXINV_JOURNALENTRY    as _TaxInvoice           on  _TaxInvoice.SalesDocument = $projection.SalesDocument
  association [0..*] to Z_I_OTC_CLOUDPACKING_DELIVERY  as _Delivery             on  _Delivery.DeliveryDocument = $projection.DeliveryDocument
  association [0..*] to Z_I_OTC_CLOUDPACKING_BILLING   as _Billing              on  _Billing.SalesDocument    = $projection.SalesDocument
                                                                                and _Billing.DeliveryDocument = $projection.DeliveryDocument
  association [0..*] to Z_I_OTC_CLOUDPACKING_ITEM_VAS  as _ItemVAS              on  _ItemVAS.SalesDocument    = $projection.SalesDocument
                                                                                and _ItemVAS.DeliveryDocument = $projection.DeliveryDocument
  association [0..*] to Z_I_OTC_CLOUDPACKING_SHIPPING  as _Shipping             on  _Shipping.DeliveryDocument = $projection.DeliveryDocument
  association [0..1] to Z_I_OTC_CLOUDPACKING_ORDTOTAL  as _OrderTotal           on  _OrderTotal.SalesDocument    = $projection.SalesDocument
                                                                                and _OrderTotal.DeliveryDocument = $projection.DeliveryDocument
  association [0..1] to Z_I_OTC_CLOUDPACKING_ORDERVAT  as _OrderVAT             on  _OrderVAT.SalesDocument    = $projection.SalesDocument
                                                                                and _OrderVAT.DeliveryDocument = $projection.DeliveryDocument
  association [0..1] to Z_I_OTC_CLOUDPACKING_SHIPCHRG  as _ShippingCharge       on  _ShippingCharge.SalesDocument    = $projection.SalesDocument
                                                                                and _ShippingCharge.DeliveryDocument = $projection.DeliveryDocument
  association [0..1] to Z_I_OTC_CLOUDPACKING_CODFEE    as _CODFee               on  _CODFee.SalesDocument    = $projection.SalesDocument
                                                                                and _CODFee.DeliveryDocument = $projection.DeliveryDocument
  association [0..1] to Z_I_OTC_CLOUDPACKING_COLAMT    as _CollectibleAmount    on  _CollectibleAmount.SalesOrder = $projection.SalesDocument

  composition [0..*] of Z_I_OTC_CLOUDPACKING_ITEM      as _Item


{
  key SalesDocument.SalesDocument,
  key DeliveryDocument.DeliveryDocument,
      SalesDocument.SalesDocumentType,
      SalesDocument.SalesOrganization,
      SalesDocument.PurchaseOrderByCustomer,
      DeliveryDocument.ZZ1_FULLFILMENT_ID_DLH                                   as FullfilmentID,
      SalesDocument.CreationDate,
      _SalesDocumentItem.ZZ1_DIGILOC_SDI                                        as DigitalLocation,
      SalesDocument.ZZ1_SITE_LANG_SDH                                           as SiteLanguage,
      SalesDocument._CustomerGroup.CustomerGroup                                as SalesDocCustomerGroup,
      SalesDocument._CustomerGroup._Text[1: Language=$session.system_language ] as CustomerGroupDesc,
      SalesDocument.ZZ1_PAYMENT_MODE_SDH                                        as PaymentType,
      cast('' as abap.char(3))                                                  as CODAmount,
      cast('' as abap.char(3))                                                  as CODCurrency,
      DeliveryDocument._DeliveryPriority.DeliveryPriorityDesc,
      _SalesDocumentItem.ZZ1_CUSTOMER_GROUP_SDI                                 as SalesDocItemCustomerGroup,
      DeliveryDocument._Partner[1: PartnerFunction='ZF'].AddressName1           as CarrierCode,
      _DeliveryDocumentItem.Plant                                               as DeliveryPlant,
      DeliveryDocument.PlannedGoodsIssueDate,
      DeliveryDocument.GoodsIssueTime,
      _TaxInvoice.FiDocnumber                                                   as TaxInvoiceNumber,
      _TaxInvoice.DocumentDate                                                  as TaxInvoiceDate,
      _TaxInvoice.CreationTime                                                  as TaxInvoiceTime,
      SalesDocument._Partner[1: PartnerFunction='AG'].AddressFullName           as CustomerFirstName,
      SalesDocument._Partner[1: PartnerFunction='AG'].AddressLastName           as CustomerLastName,
      SalesDocument._Partner[1: PartnerFunction='AG'].AddressPhoneNumber        as CustomerPhone,
      SalesDocument._Partner[1: PartnerFunction='AG'].AddressEmailAddress       as CustomerEmail,
      SalesDocument.CustomerPOType,
      case _SalesDocCancelStatus.IsFullyRejected when 'X' then 'Y' else 'N' end as SalesDocFullCancelled,
      DeliveryDocument.ZZ1_PLTTrading_DLH                                       as PLTTrading,
      DeliveryDocument.ZZ1_ZOne_DLH                                             as DeliveryZone,
      cast('' as abap.char(255))                                                as DeliveryInstructions,
      DeliveryDocument.ZZ1_AWB_DLH                                              as AWBNumber,
      cast(_OrderTotal.TotalConditionRateValue as abap.dec(24,2))               as OrderTotal,
      cast(_OrderTotal.TotalConditionAmount as abap.dec(24,2))                  as OrderSubTotal,
      cast( case when _OrderVAT.ConditionType = 'MWST'
            then _OrderVAT.TotalConditionRateValue else 0 end
            as abap.dec(24,2))                                                  as OrderVAT,
      cast( case when _OrderVAT.ConditionType = 'MWSI'
            then _OrderVAT.TotalConditionRateValue else 0 end
            as abap.dec(24,2))                                                  as OrderSubtotalTax,
      cast(_ShippingCharge.TotalConditionRateValue as abap.dec(24,2))           as ShippingCharge,
      cast( _CODFee.TotalConditionRateValue as abap.dec(24,2))                  as CODFee,
      cast( _CollectibleAmount.InitialAmount as abap.dec(24,2))
       - cast( _CollectibleAmount.CancelledAmount as abap.dec(24,2))            as CollectibleAmount,
      cast('' as abap.char(50))                                                 as Event,

      /* Associations */
      _Delivery,
      _Billing,
      _Item,
      _ItemVAS,
      _Shipping
}
