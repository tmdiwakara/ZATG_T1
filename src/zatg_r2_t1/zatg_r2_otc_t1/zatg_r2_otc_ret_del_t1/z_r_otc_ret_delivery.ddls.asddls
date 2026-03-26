@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root view for Return Delivery'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #XL,
    dataClass: #MIXED
}
define root view entity Z_R_OTC_RET_DELIVERY
  as select distinct from Z_I_OTC_RET_DELIVERY           as DelvDoc
    left outer join       I_SDDocumentMultiLevelProcFlow as _vbfa   on  _vbfa.SubsequentDocument        = DelvDoc.DeliveryDocument
                                                                    and _vbfa.PrecedingDocumentCategory = 'H'
    left outer join       I_SalesDocument                as _vbak   on _vbfa.PrecedingDocument = _vbak.SalesDocument
    left outer join       I_SalesDocumentItem            as _vbkd   on _vbfa.PrecedingDocument = _vbkd.SalesDocument
  //////                                                                    and _vbkd.SalesDocumentItem = '000010'
    left outer join       I_SDDocumentMultiLevelProcFlow as _vbfa_j on  _vbfa_j.SubsequentDocument        = DelvDoc.DeliveryDocument
                                                                    and _vbfa_j.PrecedingDocumentCategory = 'J'
    left outer join       I_SDDocumentMultiLevelProcFlow as _vbfa_c on  _vbfa_c.SubsequentDocument        = DelvDoc.DeliveryDocument
                                                                    and _vbfa_c.PrecedingDocumentCategory = 'C'
    left outer join       I_SalesDocument                as _vbak_c on _vbfa.PrecedingDocument = _vbak_c.SalesDocument
    left outer join       Z_I_OTC_RTN_AWB_UTL            as _rtnawb on _rtnawb.Delivery = _vbfa_j.PrecedingDocument
    left outer join       Z_I_OTC_CARI_BPCODE            as _bpcode on _bpcode.BpCode = DelvDoc.Customer
  association [0..1] to Z_I_PRODUCT_TYPE_MIN     as _max_product_prio       on  _max_product_prio.DeliveryDocument = DelvDoc.DeliveryDocument
  //  association [0..1] to Z_I_MAXPRODUCT_PRIORITY_RET as _max_product_prio       on  _max_product_prio.DeliveryDocument = DelvDoc.DeliveryDocument
  association [0..1] to Z_I_CA_MAPPING           as _map_fareye_delPriority on  _map_fareye_delPriority.Sapvalue1      = DelvDoc.DeliveryPriority
                                                                            and _map_fareye_delPriority.Boundaryapp    = 'FAREYE'
                                                                            and _map_fareye_delPriority.Businessobject = 'DELIVERYPRIORITY'
  association [0..1] to Z_R_OTC_ECOMCANCELLATION as _ecom_cancel            on  _ecom_cancel.OutboundDelivery = DelvDoc.DeliveryDocument
  association [0..1] to Z_I_OTC_FAREYE_INDICATOR as _feind                  on  DelvDoc.DeliveryDocumentType = _feind.DeliveryDocumentType
                                                                            and DelvDoc.DeliveryDocument     = _feind.DeliveryDocument
  association [0..1] to Z_I_OTC_PRODUCTRETAIL    as _ProductOrigin          on  DelvDoc.DeliveryDocument = _ProductOrigin.DeliveryDocument

{
  key  DelvDoc.DeliveryDocument,
       DelvDoc.SDDocumentCategory,
       DelvDoc.DeliveryDocumentType,
       DelvDoc.CreatedByUser,
       DelvDoc.CreationTime,
       //       DelvDoc.DeliveryDocument                                                       as ecomrefno,
       DelvDoc.ZZ1_FULLFILMENT_ID_DLH                                                 as ecomrefno,
       DelvDoc.CreationDate                                                           as ecomorddt,

       //       DelvDoc._partners[1: PartnerFunction='WE']._Address.DateLine                   as Dateline,
       'NA'                                                                           as Dateline,
       DelvDoc.CustomerGroup                                                          as CustomerGroup,
       //       DelvDoc.min_priority                                                           as CustomProductType,
       _max_product_prio.ProductType                                                  as CustomProductType,
       //       _vbkd.CustomerPaymentTerms                                                     as PaymentTerm,
       _vbak.ZZ1_PAYMENT_MODE_SDH                                                     as PaymentTerm,
       @Semantics.amount.currencyCode: 'TransactionCurrency'
       _vbak.TotalNetAmount                                                           as CustomInvoiceAmount,
       DelvDoc.TransactionCurrency                                                    as TransactionCurrency,

       DelvDoc._partners[1: PartnerFunction='WE']._Address.CorrespondenceLanguage     as CorrespondenceLanguage,
       //       concat_with_space(concat_with_space(concat_with_space(
       //       DelvDoc._partners[1: PartnerFunction='WE']._Address.BusinessPartnerName1,
       //       DelvDoc._partners[1: PartnerFunction='WE']._Address.BusinessPartnerName2, 1 ),
       //       DelvDoc._partners[1: PartnerFunction='WE']._Address.BusinessPartnerName3, 1),
       //       DelvDoc._partners[1: PartnerFunction='WE']._Address.BusinessPartnerName4, 1)    as BusinessPartner_sh,
       concat(
        concat(
           DelvDoc._partners[1: PartnerFunction='WE']._Address.BusinessPartnerName1,
           DelvDoc._partners[1: PartnerFunction='WE']._Address.BusinessPartnerName2 ),
         concat(
           ' ',
         concat(
           DelvDoc._partners[1: PartnerFunction='WE']._Address.BusinessPartnerName3,
           DelvDoc._partners[1: PartnerFunction='WE']._Address.BusinessPartnerName4
        )
         )
       )                                                                              as BusinessPartner_sh,
       DelvDoc._partners[1: PartnerFunction='WE']._Address.StreetName                 as streetName,
       DelvDoc._partners[1: PartnerFunction='WE']._Address.StreetPrefixName           as ADDITIONALSTREETPREFIXNAME1,
       DelvDoc._partners[1: PartnerFunction='WE']._Address.AdditionalStreetPrefixName as ADDITIONALSTREETPREFIXNAME2,
       DelvDoc._partners[1: PartnerFunction='WE']._Address.StreetSuffixName           as ADDITIONALSTREETSUFFIXNAME1,
       DelvDoc._partners[1: PartnerFunction='WE']._Address.AdditionalStreetSuffixName as ADDITIONALSTREETSUFFIXNAME2,
       DelvDoc._partners[1: PartnerFunction='WE']._Address.Region                     as REGION,
       DelvDoc._partners[1: PartnerFunction='WE']._Address.CityName                   as cityname,
       DelvDoc._partners[1: PartnerFunction='WE']._Address.PhoneNumber                as MobileNumber,
       DelvDoc._partners[1: PartnerFunction='WE']._Address.EmailAddress               as EmailAddress,
       DelvDoc._partners[1: PartnerFunction='WE']._Address.Country                    as country,
       case _rtnawb.Utilize
       when 'X' then ' '
       else _rtnawb.ReturnAwb
       end                                                                            as Customrawbno,
       _bpcode.CarrierCode                                                            as CarrierCode,
       DelvDoc.CreationDate                                                           as DeliveryDate,
       //       case
       //       when _vbak_c.ZZ1_SPL_INSTRUCT_SDH  is null or _vbak_c.ZZ1_SPL_INSTRUCT_SDH  = '' then 'Y'
       //       else 'N'
       //       end                                                                            as PickUpTask,
       //       when _vbak_c.ZZ1_PickupFlag_SDH is null or _vbak_c.ZZ1_PickupFlag_SDH = '' then ' '
       //       else _vbak_c.ZZ1_PickupFlag_SDH
       //       end                                                                            as PickUpTask,
       //       case
       //       when _vbak_c.ZZ1_SPL_INSTRUCT_SDH is null or _vbak_c.ZZ1_SPL_INSTRUCT_SDH = '' then ''
       //       else _vbak_c.ZZ1_SPL_INSTRUCT_SDH
       //       end                                                                            as CBJNo,
       _vbak_c.ZZ1_PickupFlag_SDH                                                     as PickUpTask,
       _vbak_c.ZZ1_SPL_INSTRUCT_SDH                                                   as CBJNo,
       _ecom_cancel.IsPartialCancel                                                   as IsCancelled,
       _feind.FarEyeInd                                                               as FarEyeIndicator,
       //"Fixed Vlaues Reading from Parameter table based on Ricefid
       DelvDoc._param[1: PropName1 = 'PROCESSDEFCODE'].PropertyVal1                   as CustomProcessDefCode,
       DelvDoc._param[1: PropName1 = 'SERVICETYPE'].PropertyVal1                      as CustomServiceType,
       DelvDoc._param[1: PropName1 = 'DELIVERY_TYPE'].PropertyVal1                    as CustomDeliveryType,
       DelvDoc._param[1: PropName1 = 'NONQUANTITY'].PropertyVal1                      as CustomSuspendedQty,
       DelvDoc._param[1: PropName1 = 'NOPACKETS'].PropertyVal1                        as NoOfPackets,
       DelvDoc._param[1: PropName1 = 'CODAMOUNT'].PropertyVal1                        as CodAmountReturns,
       DelvDoc._param[1: PropName1 = 'RETSTARTTIME'].PropertyVal1                     as RetStartTime,
       DelvDoc._param[1: PropName1 = 'RETENDTIME'].PropertyVal1                       as RetEndTime,
       DelvDoc._param[1: PropName1 = 'HEADERGROSSWEIGHT'].PropertyVal1                as HeaderGrossWeight,
       DelvDoc._param[1: PropName1 = 'HEADERVOLUME'].PropertyVal1                     as HeaderVolume,
       DelvDoc._param[1: PropName1 = 'RETURNDELIVERYSLOT'].PropertyVal1               as ReturnDeliverySlot,
       DelvDoc._param[1: PropName1 = 'DESCRIPTION' ].PropertyVal1                     as Description,
       ' '                                                                            as FromRegion,
       DelvDoc._param,
       DelvDoc._partners,
       _max_product_prio.ProductType                                                  as ProductType,
       case _rtnawb.Utilize
       when 'X' then ' '
       else _rtnawb.ReturnAwb
       end                                                                            as retunawbno,
       case _rtnawb.Utilize
       when 'X' then ' '
       else _rtnawb.rev_shipper
       end                                                                            as reverseShipper,
       _rtnawb.Delivery                                                               as ForwardDelivery,
       _ProductOrigin.RetCountry                                                      as FromCountry
}
