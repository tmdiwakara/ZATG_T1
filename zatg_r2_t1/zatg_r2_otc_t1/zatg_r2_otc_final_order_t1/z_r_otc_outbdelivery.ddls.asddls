/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_R_OTC_OUTBDELIVERY-----------------------------------------*
*CDS Description : Delivery Document Root View---------------------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Thushara Samaradiwakara (TM6389)   |  20250227     | DS4K901108       --*
*Description : Initial Development --------------------------------------*
*Madhavi Kuruppu (TM6383) | 2025-08-07 | DS4K901108 | For OTC-IB-I0012---*
*------------------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Delivery Document Root View'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #L,
    dataClass: #MIXED
}

define root view entity Z_R_OTC_OUTBDELIVERY
  as select distinct from Z_I_OTC_OUTBDELIVERY           as DelvDoc
    left outer join       Z_I_OTC_LATESTDOCUMENTFLOW     as _LatestFlow on _LatestFlow.SubsequentDocument = DelvDoc.DeliveryDocument
    left outer join       I_SDDocumentMultiLevelProcFlow as _vbfa       on  _vbfa.SubsequentDocument         = DelvDoc.DeliveryDocument
                                                                        and _vbfa.SubsequentDocumentCategory = _LatestFlow.SubsequentDocumentCategory
                                                                        and _vbfa.ProcessFlowLevel           = _LatestFlow.ProcessFlowLevel
    left outer join       I_SalesDocument                as _vbkd       on _vbfa.PrecedingDocument = _vbkd.SalesDocument

    left outer join       I_BillingDocumentItemBasic     as _vbrp       on _vbrp.ReferenceSDDocument = DelvDoc.DeliveryDocument

    left outer join       Z_I_PRICINGELEMENT_T2          as _pricing    on  _vbkd.SalesDocumentCondition = _pricing.PricingDocument
                                                                        and _pricing.PricingDocumentItem = '000000'

    left outer join       Z_I_TEXTFILEHEADER_T2          as _TextH      on  _TextH.TechnicalObjectType       = 'VBBK'
                                                                        and _TextH.ArchitecturalObjectNumber = DelvDoc.DeliveryDocument
                                                                        and _TextH.DocumentText              = 'RAWB'
                                                                        and _TextH.Language                  = 'E'

    left outer join       Z_I_TEXT_TYPE_DB_T2            as _TextL      on  _TextH.TechnicalObjectType = _TextL.TechnicalObjectType
                                                                        and _TextH.DocumentText        = _TextL.DocumentText
                                                                        and _TextH.Language            = _TextL.Language

  //    left outer join       I_SalesDocumentItem            as _vbap       on  _vbkd.SalesDocument     = _vbap.SalesDocument and _vbap.SalesDocumentItem = '000010'

    left outer join       Z_I_OTC_EXITCONF_API_IB        as _exitconf   on _exitconf.DeliveryNo = DelvDoc.DeliveryDocument

    left outer join       Z_I_RDPSLSDOCCOMPLETEPARTNER   as _vbpa       on  _vbpa.SDDocument      = DelvDoc.DeliveryDocument
                                                                        and _vbpa.PartnerFunction = 'ZF'
  // for ricef  OTC-OB-I0012
    left outer join       Z_I_RDPSLSDOCCOMPLETEPARTNER   as _vbpa2      on _vbpa2.SDDocument               = DelvDoc.DeliveryDocument
                                                                        and(
                                                                          (
                                                                            _vbpa2.PartnerFunction         = 'ZF'
                                                                            and DelvDoc.SDDocumentCategory = 'J'
                                                                          )
                                                                          or(
                                                                            _vbpa2.PartnerFunction         = 'ZR'
                                                                            and DelvDoc.SDDocumentCategory = 'T'
                                                                          )
                                                                        )
  // for ricef  OTC-OB-I0012
    left outer join       I_Customer                     as _kna1       on  _kna1.Customer             = _vbpa2.Supplier
                                                                        and _kna1.CustomerAccountGroup = 'Z009'
//    left outer join       Z_I_OTC_CARI_BPCODE            as _caribpcode on _caribpcode.BpCode = _vbpa.Supplier
     left outer join       Z_I_OTC_DCBC_CODES            as _caribpcode on _caribpcode.CourierBp = _vbpa2.Supplier
                                                                        and _caribpcode.Lfart = DelvDoc.DeliveryDocumentType
  //for wricef OTC-OB-I0022 to fetch Return order
    left outer join       I_SDDocumentMultiLevelProcFlow as _vbfafrddel on  _vbfafrddel.SubsequentDocument        = DelvDoc.DeliveryDocument
                                                                        and _vbfafrddel.PrecedingDocumentCategory = 'H'
    left outer join       I_SalesDocument                as _vbkdfrddel on _vbkdfrddel.SalesDocument = _vbfafrddel.PrecedingDocument


  // Start of OTC-OB-I0004 related new changes - 14-Aug-2025
    left outer join       I_SDDocumentMultiLevelProcFlow as _vbfa_c     on  _vbfa_c.SubsequentDocument        = DelvDoc.DeliveryDocument
                                                                        and _vbfa_c.PrecedingDocumentCategory = 'C'
    left outer join       I_SalesDocument                as _vbkd_c     on _vbkd_c.SalesDocument = _vbfa_c.PrecedingDocument

  // End of OTC-OB-I0004 related new changes - 14-Aug-2025
     left outer join      I_SalesOrganization         as _tvko     on _tvko.SalesOrganization = _vbkd_c.SalesOrganization
    left outer join       Z_I_OTC_ORDPAYMNT                as _ordpamnt on _ordpamnt.SalesOrder =  _vbkd_c.SalesDocument
                                                                       and  _ordpamnt.TranscnType = 'CREATE'  
    left outer join       I_JournalEntry                   as _journal   on _journal.AccountingDocument = _ordpamnt.FiDocnumber
                                                                       and _journal.CompanyCode = _tvko.CompanyCode
//                                                                       and _journal.FiscalYear = substring(#system_data,1,4)
  association [1..*] to Z_I_OTC_SHIPMENTEXIT          as _shipmentexit           on _shipmentexit.DeliveryNo = DelvDoc.DeliveryDocument                                        
  association [0..*] to Z_I_OTC_SALESDOCUMENTITEM     as _vbap                   on _vbkd.SalesDocument = _vbap.SalesOrder
  //  association [0..*] to Z_I_OTC_SALESORDERVALADDEDSRVC as _ValueAddedService  on  _ValueAddedService.SalesOrder  = _vbkd.SalesDocument
  //                                                                              and _ValueAddedService.SalesOrderItem = _vbap.SalesOrderItem
  //  association [0..*] to Z_I_OTC_OUTBDELIVERYITEM as _OutbDelvItm1 on _OutbDelvItm1.DeliveryDocument = DelvDoc.DeliveryDocument

  //and _vbap.SalesDocumentItem = '000010'
  association [1..*] to Z_I_OTC_RETDEL_GATEPASS       as _gatepass               on _gatepass.DeliveryDocument = DelvDoc.DeliveryDocument
  association [1..1] to Z_I_DUBAI_CUSCO               as _dubaicus               on _dubaicus.DeliveryType = DelvDoc.DeliveryDocumentType
  association [0..*] to Z_I_OTC_RETDELITEM_DETAILS    as _retdelitem             on _retdelitem.DeliveryDocument = DelvDoc.DeliveryDocument
  association [0..*] to Z_I_OTC_RETURN_ORDER          as _returnOrder            on _returnOrder.Delivery = DelvDoc.DeliveryDocument
  association [0..*] to Z_I_PTP_DELIVERYDOCUMENT      as _StockDetails           on _StockDetails.DeliveryDocument = DelvDoc.DeliveryDocument
  // Start of OTC-OB-I0004 related new changes - 14-Aug-2025
//  association [0..1] to Z_I_MAXPRODUCT_PRIORITY       as _max_product_prio       on _max_product_prio.DeliveryDocument = _max_product_prio.DeliveryDocument
  association [0..1] to Z_I_PRODUCT_TYPE_MIN       as _max_product_prio       on _max_product_prio.DeliveryDocument = DelvDoc.DeliveryDocument
  association [0..1] to Z_I_OTC_FEDELTYPEMAP          as _map_fareye_delPriority on _map_fareye_delPriority.DeliveryPriority = DelvDoc.DeliveryPriorityStr
  //and _map_fareye_delPriority.Boundaryapp    = 'FAREYE'
  //and _map_fareye_delPriority.Businessobject = 'DELIVERYPRIORITY'
  association [0..1] to Z_R_OTC_ECOMCANCELLATION      as _ecom_cancel            on _ecom_cancel.OutboundDelivery = DelvDoc.DeliveryDocument
  // End of OTC-OB-I0004 related new changes - 14-Aug-2025
  // Start of OTC-OB-I0008 related new changes - 23-Sep-2025
  association [0..1] to Z_I_DELIVERY_DCBC_BPCODE      as _dcbc_bpcode            on _dcbc_bpcode.DeliveryDocument = DelvDoc.DeliveryDocument
  association [0..*] to Z_I_OTC_DELITEM_HSCODE_CUNTRY as _itemHS                 on _itemHS.DeliveryDocument = DelvDoc.DeliveryDocument
  association [0..1] to Z_I_OTC_OUTBDEL_TOTAL_PRICE   as _itemtotal              on _itemtotal.DeliveryDocument = DelvDoc.DeliveryDocument

  // End of OTC-OB-I0008 related new changes - 23-Sep-2025
  //Start of change OTC-OB-I0022 - for return delivery
  association [0..1] to Z_I_OTC_LMD_TRANSIN           as _lmdtrnsin              on _lmdtrnsin.OrderNumber = DelvDoc.DeliveryDocument
  association [0..1] to Z_I_OTC_ORDPAYMNT             as _paymntret               on _paymntret.SalesOrder = _vbfafrddel.PrecedingDocument
                                                                                 and _paymntret.TranscnType = 'CREATE'
 //End of change OTC-OB-I0022
 
  association [0..1] to Z_I_OTC_ORDPAYMNT             as _ordpaymnt              on _ordpaymnt.SalesOrder = _vbkd.SalesDocument

  association [0..1] to Z_I_OTC_PRODUCTRETAIL       as _ProductOrigin          on  DelvDoc.DeliveryDocument = _ProductOrigin.DeliveryDocument   
   
  association[0..1] to Z_I_OTC_SUSPENDED_QTY  as _SuspendedQty                 on   _vbfa_c.SubsequentDocument   =  _SuspendedQty.Delivery
                                                                               and  _vbfa_c.PrecedingDocument    =  _SuspendedQty.salesorder                                                                             
{
  key DelvDoc.DeliveryDocument,
      DelvDoc.SDDocumentCategory,
      DelvDoc.Supplier,
      DelvDoc.CreatedByUser,
      DelvDoc.CreationDate,
      DelvDoc.CreationTime,
      DelvDoc.LastChangedByUser,
      DelvDoc.LastChangeDate,
      DelvDoc.TransactionCurrency,
      DelvDoc.IncotermsClassification,
      DelvDoc.Warehouse,
      DelvDoc.DeliveryDate,
//      DelvDoc.CustomerGroup,
      DelvDoc._param[1: PropName1 = 'CUSTOMERGROUP'].PropertyVal1                        as  CustomerGroup,
      DelvDoc.OverallGoodsMovementStatus,
      DelvDoc.SalesOrganization,
      //DelvDoc.shipmentType, // this is incorrect records getting duplicate @ThusharaS

      DelvDoc.DeliveryDocumentType,
      cast(DelvDoc.SalesOrganization as rcomp_d)                                     as CompanyCode,

      _vbfa.SubsequentDocument,
      //_vbfa.PrecedingDocument, //@t Records Duplicates 20-Mar-2025
      //_vbkd.SalesDocument,//@t Records Duplicates 20-Mar-2025
      //_vbkd.SalesDocumentCondition,//@t Records Duplicates 20-Mar-2025
      _pricing.PricingDocument,

      /* Custom Fields */
      @DefaultAggregation:#NONE
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _pricing.ConditionAmount                                                       as CODAmount,
      @DefaultAggregation:#NONE
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _vbkd.TotalNetAmount                                                           as InvoiceAmount,
      DelvDoc.NoOfPackages,
      DelvDoc.ReturnReason                                                           as CustomRetReason,
      /* Dummy Fields */
      //      Commented by karthik on 22/09/25 before new changes
      //      _vbkd.PurchaseOrderByCustomer                                                  as EcomRefNo,
      //      _vbkd.CustomerPurchaseOrderDate                                                as EcomOrdDT,
      case
       when DelvDoc.SDDocumentCategory = 'J' then  _vbkd_c.PurchaseOrderByCustomer
       when DelvDoc.SDDocumentCategory = 'T' then  _vbkdfrddel.PurchaseOrderByCustomer
       else ' '
       end                                                                           as EcomRefNo,
      case
      when DelvDoc.SDDocumentCategory = 'J' then DelvDoc.CreationDate
      when DelvDoc.SDDocumentCategory = 'T' then  _vbkd.CustomerPurchaseOrderDate
      else ' '
      end                                                                            as EcomOrdDT,
      //      Commented by karthik on 22/09/25 before new changes
      //      DelvDoc._param8[1: PropName1 = 'CUSTOMMODE'].PropertyVal1                      as CustomMode,
      case
      when DelvDoc.SDDocumentCategory = 'J' then 'F'
      when DelvDoc.SDDocumentCategory = 'T' then 'R'
      else ' '
      end                                                                            as CustomMode,


      //      _vbrp.BillingDocument                                                          as CustomInvocieNo, // this is incorrect records getting duplicate @ThusharaS
      //      _vbrp.CreationDate                                                             as CustomInvocieDate, // this is incorrect records getting duplicate @ThusharaS
      //      Below Commented by karthik on 22/09/25 before new changes
      //      DelvDoc._param8[1: PropName1 = '    '].PropertyVal1                 as CustomOrderMode,
      case
      when DelvDoc.SDDocumentCategory = 'J' then 'F'
      when DelvDoc.SDDocumentCategory = 'T' then 'R'
      else ' '
      end                                                                            as CustomOrderMode,

      DelvDoc._param8[1: PropName1 = 'CUSTOMCANCELLATIONREASON'].PropertyVal1        as CustomCancellationReason,
      DelvDoc._param8[1: PropName1 = 'CUSTOMTOTALNOOFINVOICEPAGES'].PropertyVal1     as CustomTotalNoOfInvoicePages,
      DelvDoc._param8[1: PropName1 = 'CUSTOMINVOICETYPE'].PropertyVal1               as CustomInvoiceType,
      DelvDoc._param8[1: PropName1 = 'CUSTOMITEMLOCATION'].PropertyVal1              as CustomItemLocation,
      case DelvDoc.SDDocumentCategory
      when 'T' then
        _vbkd.PurchaseOrderByCustomer
      else ''
      end                                                                            as SalesOrder,
      DelvDoc._param8[1: PropName1 = 'CUSTOMRETORDERMODE'].PropertyVal1              as CustomRetOrderMode,
      DelvDoc._param8[1: PropName1 = 'HEADERWEIGHTUNIT'].PropertyVal1                as HeaderWeightUnit,
      DelvDoc._param8[1: PropName1 = 'CUSTOMDISVALUE'].PropertyVal1                  as CustomDisValue,
      DelvDoc._param8[1: PropName1 = 'CUSTOMGOODSCONDITIONS'].PropertyVal1           as CustomGoodsConditions,

//      _vbkd.CustomerPaymentTerms                                                     as PaymentTerm,
       _vbkd.ZZ1_PAYMENT_MODE_SDH                                                    as PaymentTerm,
      _map_fareye_delPriority.SAPVALUE2                                              as DeliverySlot,
      //      _vbkd.AgreedDeliveryTime                                                       as StartTime,
      //      _vbkd.AgreedDeliveryTime                                                       as EndTime,
      //DelvDoc._Item.DeliveryPriority                                                 as StartTime, // this is incorrect records getting duplicate @ThusharaS
      //DelvDoc._Item.DeliveryPriority                                                 as EndTime, // this is incorrect records getting duplicate @ThusharaS
      _vbkd.AgreedDeliveryTime,
      _TextL.Note                                                                    as TextElementText,

      concat_with_space(concat_with_space(concat_with_space(
       DelvDoc._partners[1: PartnerFunction='WE']._Address.BusinessPartnerName1,
       DelvDoc._partners[1: PartnerFunction='WE']._Address.BusinessPartnerName2, 1 ),
       DelvDoc._partners[1: PartnerFunction='WE']._Address.BusinessPartnerName3, 1),
       DelvDoc._partners[1: PartnerFunction='WE']._Address.BusinessPartnerName4,1)   as BusinessPartnerNames,

      concat_with_space(concat_with_space(concat_with_space(
      DelvDoc._partners[1: PartnerFunction='XL']._Address.BusinessPartnerName1,
      DelvDoc._partners[1: PartnerFunction='XL']._Address.BusinessPartnerName2, 1),
      DelvDoc._partners[1: PartnerFunction='XL']._Address.BusinessPartnerName3, 1),
      DelvDoc._partners[1: PartnerFunction='XL']._Address.BusinessPartnerName4,1)    as BusinessPartnerNamesxl,
      DelvDoc._partners[1: PartnerFunction='WE']._Address.StreetName                 as StreetName,
      DelvDoc._partners[1: PartnerFunction='WE']._Address.Country                    as Country,
      DelvDoc._partners[1: PartnerFunction='WE']._Address.CorrespondenceLanguage     as CorrespondenceLanguage,
      DelvDoc._partners[1: PartnerFunction='WE']._Address.StreetPrefixName           as StreetPrefixName1,
      DelvDoc._partners[1: PartnerFunction='WE']._Address.AdditionalStreetPrefixName as AdditionalStreetPrefixName,
      DelvDoc._partners[1: PartnerFunction='WE']._Address.Region                     as Region,
      DelvDoc._partners[1: PartnerFunction='WE']._Address.CityName                   as CityName,
      DelvDoc._partners[1: PartnerFunction='WE']._Address.PhoneNumber                as MobileNumber,
      DelvDoc._partners[1: PartnerFunction='WE']._Address.StreetSuffixName           as StreetSuffixName1,
      DelvDoc._partners[1: PartnerFunction='WE']._Address.AdditionalStreetSuffixName as AdditionalStreetSuffixName,
      DelvDoc._partners[1: PartnerFunction='WE']._Address.EmailAddress               as EmailAddress,
      DelvDoc._partners[1: PartnerFunction='WE']._Address.POBox                      as POBox,
      DelvDoc._partners[1: PartnerFunction='WE']._Address.DateLine                   as DateLine,
      DelvDoc._partners[1: PartnerFunction='WE'].VATRegistration                     as VATRegistration,

      DelvDoc._param[1: PropName1 = 'ZZ1_DESCRIPTION'].PropertyVal1                  as Description,
      DelvDoc._param[1: PropName1 = 'HEADERGROSSWEIGHT'].PropertyVal1                as HeaderGrossWeight,
      DelvDoc._param[1: PropName1 = 'HEADERVOLUME'].PropertyVal1                     as HeaderVolume,
//      DelvDoc._param[1: PropName1 = 'ZZ1_NON_SUS_QTY'].PropertyVal1                  as NonQuantity,
      _SuspendedQty.NonSuspendedQty                                                   as NonQuantity,
      DelvDoc._param[1: PropName1 = 'ZZ1_PRODEF_CODE'].PropertyVal1                  as ProductCode,
      DelvDoc._param[1: PropName1 = 'ZZ1_DELTYPE'].PropertyVal1                      as DeliveryType,

      _vbkd.SalesDocumentType                                                        as SalesOrderType,

      DelvDoc.CustomReverseAWB,
      //DelvDoc._Item.AdditionalCustomerGroup1, // this is incorrect records getting duplicate @ThusharaS
      //DelvDoc._Item.DeliveryPriority                                                 as DeliveryPriority1, // this is incorrect records getting duplicate @ThusharaS
      //_vbap.DeliveryPriority                                                         as Servicetype, // this is incorrect records getting duplicate @ThusharaS

      // Start of Added by TM6906 - Rajat
      _vbkd.SalesDocument                                                            as SalesDocument,
      _vbap.SalesOrder                                                               as VbapSalesOrder,
      //_vbap.SalesOrderItem                                                           as VbapSalesOrderItem, // this is incorrect records getting duplicate @ThusharaS
      //      _vbkd.PurchaseOrderByCustomer as PurchaseOrderByCustomer,
      //_vbap.SalesDocumentItem as SalesDocumentItem,
      // End of Added by TM6906 - Rajat


      //Start of OTC-OB-I0037-Delivery Confirmation (Email) - SFMC
      DelvDoc._partners[1: PartnerFunction='WE']._Address.BusinessPartnerName1       as BusinessPartnerName1,
      DelvDoc._partners[1: PartnerFunction='WE']._Address.BusinessPartnerName2       as BusinessPartnerName2,
      _vbkd.ZZ1_SITE_LANG_SDH                                                        as SiteLanguage,
      //_vbap.ZZ1_DIGILOC_SDI                                                          as DigiLocation, // this is incorrect records getting duplicate @ThusharaS
      _vbkd.ZZ1_INVOICELINK_SDH                                                      as InvoiceLink,
      //End of OTC-OB-I0037-Delivery Confirmation (Email) - SFMC

      // Start of OTC-IB-I0012-SMS Integration with SFMC
      concat_with_space(concat_with_space(
      DelvDoc._partners[1: PartnerFunction='AG']._Address.BusinessPartnerName1,
      DelvDoc._partners[1: PartnerFunction='AG']._Address.BusinessPartnerName2, 1),
      DelvDoc._partners[1: PartnerFunction='AG']._Address.BusinessPartnerName3, 1)   as RecipientName,

      concat_with_space(concat_with_space(concat_with_space(concat_with_space(concat_with_space(
      DelvDoc._partners[1: PartnerFunction='WE']._Address.StreetName,
      DelvDoc._partners[1: PartnerFunction='WE']._Address.StreetPrefixName, 1),
      DelvDoc._partners[1: PartnerFunction='WE']._Address.AdditionalStreetPrefixName, 1),
      DelvDoc._partners[1: PartnerFunction='WE']._Address.District, 1),
      DelvDoc._partners[1: PartnerFunction='WE']._Address.CityName, 1),
      DelvDoc._partners[1: PartnerFunction='WE']._Address.Country, 1)                as DestinationAddressLong,

      DelvDoc._partners[1: PartnerFunction='AG']._Address.EmailAddress               as ContactKey,
      DelvDoc._partners[1: PartnerFunction='AG']._Address.EmailAddress               as CustomerIDNT,
      DelvDoc._partners[1: PartnerFunction='AG']._Address.PhoneNumber                as MobileNumberSP,
      case
       when DelvDoc.SDDocumentCategory = 'J' then DelvDoc.AWB
       when DelvDoc.SDDocumentCategory = 'T' then DelvDoc.CustomReverseAWB
       else ' '
      end                                                                            as AWBNumber,
      DelvDoc.ETA                                                                    as ETA,
      DelvDoc.WorkerName                                                             as WorkerName,
      case
          when  ( DelvDoc.SDDocumentCategory = 'J' and _vbpa2.PartnerFunction = 'ZF' and _kna1.CustomerCorporateGroup = 'ONFL' ) or
                ( DelvDoc.SDDocumentCategory = 'T' and _vbpa2.PartnerFunction = 'ZR' and _kna1.CustomerCorporateGroup = 'ONFL' )
          then 'Y'
           else 'N'
      end                                                                            as IsONFL,
      _vbkd_c.ZZ1_SITE_LANG_SDH                                                      as SiteLanguageReturn,
      // End of OTC-IB-I0012-SMS Integration with SFMC

      // Start of OTC-OB-I0004 related new changes - 14-Aug-2025
      DelvDoc.DeliveryPriority                                                       as DeliveryPriority,
      DelvDoc._param[1: PropName1 = 'ZZ1_NO_OF_PACKETS'].PropertyVal1                as NoOfPackets,
      _vbkd_c.AdditionalCustomerGroup1                                               as VATRefundFlag,
      _max_product_prio.ProductType                                                  as ProductType,
//       _max_product_prio.ProductType          as ProductType,
      _map_fareye_delPriority.BOUNDARYAPPVALUE2                                      as StartTime,
      _map_fareye_delPriority.BOUNDARYAPPVALUE3                                      as EndTime,
      _map_fareye_delPriority.Boundaryappvalue1                                      as ServiceType,
      _ecom_cancel.IsPartialCancel                                                   as IsCancelled,
      _vbkd.PurchaseOrderByCustomer,
      // End of OTC-OB-I0004 related new changes

      /* Associations */

      DelvDoc._Item,
      DelvDoc._Supplier,
      case
       when DelvDoc.SDDocumentCategory = 'J' then DelvDoc.AWB
       else ' '
       end                                                                           as TransportDocNo,
      case
       when DelvDoc.SDDocumentCategory = 'J' then _caribpcode.EcomBscode
       else ' '
       end                                                                           as TransportProviderCode,
//      _exitconf.AirWaybillNo                                                         as TransportDocNo,
//      _caribpcode.CarrierCode                                                        as TransportProviderCode,
      _shipmentexit                                                                  as ShipmentExit,
      _vbap                                                                          as _SalesDocumentItem,
      // _vbap._ValueAddedService                                                       as _ValueAddedService, // this is incorrect - VbapSalesOrderItem @ThusharaS
      _gatepass                                                                      as GatePass,
      DelvDoc.RAWBNumber                                                             as TransportDocRetAWB,
      //_dubaicus.ExportCo                                                             as TransportProviderCodeReturn, // this is incorrect records getting duplicate @ThusharaS
      _vbkdfrddel.PurchaseOrderByCustomer                                            as ReferenceID,
      _paymntret.FiDocnumber                                                         as InvoiceNumber,
      //_dubaicus.EcomBc                                                               as EcomOrgCode, // this is incorrect records getting duplicate @ThusharaS
      _retdelitem                                                                    as ReturnDeliveryItem,
      _returnOrder                                                                   as _ReturnOrder,
      _StockDetails                                                                  as StockDetails,
      // _brandFarey
      // Start of OTC-OB-I0008 related new changes - 23-Sep-2025
      DelvDoc.BlockChain                                                             as BlockChain,
      _ordpamnt.FiDocnumber                                                          as CustomInvocieNo,
      _journal.DocumentDate                                                          as CustomInvocieDate,
//      ' '                                                                            as CustomInvocieNo,                                                     
//      ' '                                                                            as CustomInvocieDate,
      _dcbc_bpcode.BrokBscode                                                        as CustomBrokerBusCode,
      _dcbc_bpcode.EcomBscode                                                        as CustomEcomBusCode,
      _dcbc_bpcode.ExpoCode                                                          as CustomExporterCode,
      _dcbc_bpcode.LospBscode                                                        as CustomLogisticBusCode,
      _vbkd.DistributionChannel                                                      as DistributionChannel,
      _itemtotal.TotalSellingPrice                                                   as CustomValueOfGoods,
      _itemtotal.TotalSellingPrice                                                   as CustomOriginalValueOfGoods,
      _itemHS                                                                        as ItemHS,
      // End of OTC-OB-I0008 related new changes - 23-Sep-2025
      //Start of change OTC-OB-I0022
      _lmdtrnsin.ShippingBusCode                                                     as TransportProviderCodeReturn,
      ' '                                                                            as ReturnRequestNo,
      //End of change OTC-OB-I0022
      _ordpaymnt.TaxdocUrl                                                           as TaxDocumentURL,
       _vbkd.PurchaseOrderByCustomer                                                 as EcomRefno_2,
       _ProductOrigin.CountryOfOrigin                                                as FromCountry,
       DelvDoc.fullfillmentID,
       DelvDoc._param[1: PropName1 = 'SPECIALINSTR'].PropertyVal1                   as SpecialInstructions
       
}
