/*-------------------------------------------------------------------------*
*                       CDS-View Change Tracking                           *
*--------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_ORD_SEARCH_PROD_ITEMS----------------------------------*
*CDS Description : Product items for order search--------------------------*
*--------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport----*
*Yasitha Lokunarangoda (TM6875)     |  20251217     | DS4K908437       ----*
*Description : Initial Development ----------------------------------------*
*--------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Product items for order search'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_ORD_SEARCH_PROD_ITEMS
  as select from    I_SalesDocumentItem as SalesDocumentItem
    inner join      I_SalesDocument     as SalesDocument on SalesDocumentItem.SalesDocument = SalesDocument.SalesDocument
    inner join      I_Product           as Product       on SalesDocumentItem.Material = Product.Product
    left outer join Z_I_MDM_BRANDS      as Brand         on Product.Brand = Brand.brand_id

  association [0..1] to Z_I_OTC_ORD_SEARCH_CUSTOMER as _Customer      on  $projection.SalesDocument = _Customer.SalesDocument
  association [0..1] to Z_I_OTC_ORD_SEARCH_COND_AMT as _TaxTotal      on  SalesDocument.SalesDocument         = _TaxTotal.SalesDocument
                                                                      and SalesDocumentItem.SalesDocumentItem = _TaxTotal.SalesDocumentItem
                                                                      and _TaxTotal.ConditionType             = 'MWSI'
  association [0..1] to Z_I_OTC_ORD_SEARCH_COND_AMT as _RegularPrice  on  SalesDocument.SalesDocument         = _RegularPrice.SalesDocument
                                                                      and SalesDocumentItem.SalesDocumentItem = _RegularPrice.SalesDocumentItem
                                                                      and _RegularPrice.ConditionType         = 'ZPR1'
  association [0..1] to Z_I_OTC_ORD_SEARCH_COND_AMT as _ShippingPrice on  SalesDocument.SalesDocument         = _ShippingPrice.SalesDocument
                                                                      and SalesDocumentItem.SalesDocumentItem = _ShippingPrice.SalesDocumentItem
                                                                      and _ShippingPrice.ConditionType        = 'PN10'
{
  key SalesDocumentItem.SalesDocument,
  key SalesDocumentItem.SalesDocumentItem,
      cast('' as abap.char(40))                                                                          as ItemID,
      SalesDocumentItem.ZZ1_SHIPMENTID_SDI                                                               as ShipmentID,
      SalesDocumentItem.SalesDocumentItemCategory                                                        as ItemCategory,
      SalesDocumentItem.OrderQuantityUnit                                                                as ItemQuantityUnit,
      @Semantics.quantity.unitOfMeasure: 'ItemQuantityUnit'
      SalesDocumentItem.OrderQuantity                                                                    as ItemQuantity,
      _TaxTotal.TotalConditionAmount                                                                     as AdjustedTax,
      _TaxTotal.TotalConditionRateValue                                                                  as TaxRate,
      _RegularPrice.TotalConditionAmount                                                                 as RegularPrice,
      _ShippingPrice.TotalConditionAmount                                                                as ShippingPrice,
      SalesDocumentItem.DeliveryPriority                                                                 as DeliveryPriority,
      SalesDocumentItem._DeliveryPriority.DeliveryPriorityDesc                                           as DeliveryPriorityDesc,
      SalesDocumentItem.ZZ1_DELTIME_SDI                                                                  as DeliveryTime,
      @Semantics.quantity.unitOfMeasure: 'ItemQuantityUnit'
      case when SalesDocumentItem.SalesDocumentRjcnReason = 'C' then SalesDocumentItem.OrderQuantity end as CancelledQuantity,
      SalesDocumentItem.TransactionCurrency,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      SalesDocumentItem.NetAmount,
      SalesDocumentItem.Material                                                                         as Product,
      SalesDocumentItem.ZZ1_MATDESCRIPTION_SDI                                                           as ProductDescription,
      Brand._Text[1: Language = $session.system_language ].Description                                   as Brand,
      Product._Text[1: Language = $session.system_language ].ProductName,
      ''                                                                                                 as IsFurniture,
      SalesDocumentItem.AdditionalMaterialGroup2                                                         as IsReturnable,
      SalesDocumentItem.AdditionalMaterialGroup5                                                         as IsCancellable,
      cast('' as abap.char(20))                                                                          as ColorValue,
      cast('' as abap.char(20))                                                                          as SizeValue,
      cast(0 as abap.dec( 15, 2 ))                                                                       as PriceAfterItemDiscount,
      cast(0 as abap.dec( 15, 2 ))                                                                       as PriceAfterorderDiscount,
      SalesDocumentItem.ZZ1_BonusProduct_SDI                                                             as BonusProduct,
      cast('' as abap.char(30))                                                                          as GiftCardCode,
      _Customer.EmailAddress                                                                             as GiftReceipientEmail,
      SalesDocument._Partner[1: PartnerFunction = 'WE']._OrgNamePostalAddress.AddresseeName1             as GiftReceipientName1,
      SalesDocument._Partner[1: PartnerFunction = 'WE']._OrgNamePostalAddress.AddresseeName2             as GiftReceipientName2,
      SalesDocument._Partner[1: PartnerFunction = 'WE']._OrgNamePostalAddress.AddresseeName3             as GiftReceipientName3,
      SalesDocument._Partner[1: PartnerFunction = 'WE']._OrgNamePostalAddress.AddresseeName4             as GiftReceipientName4,
      cast('' as abap.char(300))                                                                         as GiftCardTemplate,
      case when Product.ProductGroup = 'ZFIF' then 'X' end                                               as IsGiftCard
}
