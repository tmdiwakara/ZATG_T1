@AbapCatalog.sqlViewName: 'ZVWB2_VBRKVBRP'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@ObjectModel.usageType.serviceQuality: #P
@ObjectModel.usageType.dataClass: #TRANSACTIONAL
@ObjectModel.usageType.sizeCategory: #XL
@ClientHandling.type: #INHERITED
@ClientHandling.algorithm: #SESSION_VARIABLE
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Business Volume from Billing Document'
//@AccessControl.personalDatablocking: #('TRANSACTIONAL DATA')
define view ZVWB2_VBRKVBRP_1
  as select from I_BillingDocumentItemBasic as vbrp
    inner join   I_BillingDocumentBasic     as vbrk    on vbrk.BillingDocument = vbrp.BillingDocument
    inner join   I_BillingDocumentType      as tvfk    on tvfk.BillingDocumentType = vbrk.BillingDocumentType
    inner join   I_Product                  as product on product.Product      = vbrp.Product
    inner join   I_BrandText                as brand   on  brand.Brand         = product.Brand
                                                       and brand.Language      = $session.system_language
    association [0..1] to Z_I_BUSINESSPARTNERSLSAREATAX as _AreaTax on $projection.CompanyCode = _AreaTax.CompanyCode

{
  key vbrp.BillingDocument,
  key vbrp.BillingDocumentItem,
      vbrk.BillingDocumentType,
      @Semantics.currencyCode
      vbrp.TransactionCurrency,
      vbrk.SalesOrganization,
      vbrk.DistributionChannel,
      vbrp.Division,
      vbrk.SoldToParty               as kunnr,
      vbrk.PayerParty,
      vbrk.SDDocumentCategory,
      vbrk.CompanyCode,
      vbrk.BillingDocumentDate,
      vbrp.Product,
      vbrp.VolumeRebateGroup,
      vbrp.MaterialCommissionGroup,
      vbrp.ShipToParty               as kunwe,
      vbrk.ContractAccount,
      @Semantics.unitOfMeasure
      vbrp.BaseUnit,
      //in case of Credit/Debit Memo Request releted billing docs, only the amounts should be taken into account
      //except when ARM is used (MSR_ID reflects is filled), then the quantity must be considered
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      case
      when ( vbrp.SalesSDDocumentCategory = 'K' or vbrp.SalesSDDocumentCategory = 'L') and vbrp.ProcessIdentificationNumber is initial then
       cast( vbrp.BillingQuantityInBaseUnit * 0 as fklmg )
      when vbrp.ReturnItemProcessingType = 'X' or vbrp.ReturnItemProcessingType = 'A' then
      -vbrp.BillingQuantityInBaseUnit
      else
       vbrp.BillingQuantityInBaseUnit
      end                      as fklmg,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      case
      when vbrk.SDDocumentCategory = 'N' or vbrk.SDDocumentCategory = 'O' or vbrk.SDDocumentCategory = '6' then
      -vbrp.NetAmount
      else
       vbrp.NetAmount
      end                            as netwr,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      case
      when vbrk.SDDocumentCategory = 'N' or vbrk.SDDocumentCategory = 'O' or vbrk.SDDocumentCategory = '6' then
      -vbrp.TaxAmount
      else
       vbrp.TaxAmount
      end                            as mwsbp,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      case
      when vbrk.SDDocumentCategory = 'N' or vbrk.SDDocumentCategory = 'O' or vbrk.SDDocumentCategory = '6' then
      -vbrp.GrossAmount
      else
       vbrp.GrossAmount
      end                            as brtwr,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      case
      when vbrk.SDDocumentCategory = 'N' or vbrk.SDDocumentCategory = 'O' or vbrk.SDDocumentCategory = '6' then
      -vbrp.Subtotal1Amount
      else
       vbrp.Subtotal1Amount
      end                            as kzwi1,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      case
      when vbrk.SDDocumentCategory = 'N' or vbrk.SDDocumentCategory = 'O' or vbrk.SDDocumentCategory = '6' then
      -vbrp.Subtotal2Amount
      else
       vbrp.Subtotal2Amount
      end                            as kzwi2,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      case
      when vbrk.SDDocumentCategory = 'N' or vbrk.SDDocumentCategory = 'O' or vbrk.SDDocumentCategory = '6' then
      -vbrp.Subtotal3Amount
      else
       vbrp.Subtotal3Amount
      end                            as kzwi3,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      case
      when vbrk.SDDocumentCategory = 'N' or vbrk.SDDocumentCategory = 'O' or vbrk.SDDocumentCategory = '6' then
      -vbrp.Subtotal4Amount
      else
       vbrp.Subtotal4Amount
      end                            as kzwi4,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      case
      when vbrk.SDDocumentCategory = 'N' or vbrk.SDDocumentCategory = 'O' or vbrk.SDDocumentCategory = '6' then
      -vbrp.Subtotal5Amount
      else
       vbrp.Subtotal5Amount
      end                            as kzwi5,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      case
      when vbrk.SDDocumentCategory = 'N' or vbrk.SDDocumentCategory = 'O' or vbrk.SDDocumentCategory = '6' then
      -vbrp.Subtotal6Amount
      else
       vbrp.Subtotal6Amount
      end                            as kzwi6,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      case
      when vbrk.SDDocumentCategory = 'N' or vbrk.SDDocumentCategory = 'O' or vbrk.SDDocumentCategory = '6' then
      -vbrp.RebateBasisAmount
      else
       vbrp.RebateBasisAmount
      end                            as bonba,
      vbrp.ProfitCenter,
      vbrp.AdditionalMaterialGroup1,
      vbrp.AdditionalMaterialGroup2,
      vbrp.AdditionalMaterialGroup3,
      vbrp.AdditionalMaterialGroup4,
      vbrp.AdditionalMaterialGroup5,
      vbrp.TaxCode                   as mwskz,
      vbrp.TaxJurisdiction,
      vbrp.ProductGroup,
      vbrp.ProductHierarchyNode,
      vbrp.ServicesRenderedDate,
      vbrp.ReturnItemProcessingType,
      //in case of Credit/Debit Memo Request releted billing docs, only the amounts should be taken into account
      //except when ARM is used (MSR_ID reflects is filled), then the quantity must be considered
      @Semantics.quantity.unitOfMeasure: 'BillingQuantityUnit'
      case
      when ( vbrp.SalesSDDocumentCategory = 'K' or vbrp.SalesSDDocumentCategory = 'L' ) and vbrp.ProcessIdentificationNumber is initial then
       cast( vbrp.BillingQuantity * 0 as fkimg )
      when vbrp.ReturnItemProcessingType = 'X' or vbrp.ReturnItemProcessingType = 'A' then
      -vbrp.BillingQuantity
      else
       vbrp.BillingQuantity
      end                      as fkimg,
      @Semantics.unitOfMeasure
      vbrp.BillingQuantityUnit,
      //in case of Credit/Debit Memo Request releted billing docs, only the amounts should be taken into account
      //except when ARM is used (MSR_ID reflects is filled), then the weight must be considered
      @Semantics.quantity.unitOfMeasure: 'ItemWeightUnit'
      case
      when ( vbrp.SalesSDDocumentCategory = 'K' or vbrp.SalesSDDocumentCategory = 'L' ) and vbrp.ProcessIdentificationNumber is initial then
       cast( vbrp.ItemNetWeight * 0 as ntgew_15 )
      when vbrp.ReturnItemProcessingType = 'X' or vbrp.ReturnItemProcessingType = 'A' then
      -vbrp.ItemNetWeight
      else
       vbrp.ItemNetWeight
      end                      as ntgew,
      //in case of Credit/Debit Memo Request releted billing docs, only the amounts should be taken into account
      //except when ARM is used (MSR_ID reflects is filled), then the weight must be considered
      @Semantics.quantity.unitOfMeasure: 'ItemWeightUnit'
      case
      when ( vbrp.SalesSDDocumentCategory = 'K' or vbrp.SalesSDDocumentCategory = 'L' ) and vbrp.ProcessIdentificationNumber is initial then
       cast( vbrp.ItemGrossWeight * 0 as brgew_15 )
      when vbrp.ReturnItemProcessingType = 'X' or vbrp.ReturnItemProcessingType = 'A' then
      -vbrp.ItemGrossWeight
      else
       vbrp.ItemGrossWeight
      end                      as brgew,
      @Semantics.unitOfMeasure
      vbrp.ItemWeightUnit,
      //in case of Credit/Debit Memo Request releted billing docs, only the amounts should be taken into account
      //except when ARM is used (MSR_ID reflects is filled), then the volume must be considered
      @Semantics.quantity.unitOfMeasure: 'ItemVolumeUnit'
      case
      when ( vbrp.SalesSDDocumentCategory = 'K' or vbrp.SalesSDDocumentCategory = 'L' ) and vbrp.ProcessIdentificationNumber is initial then
       cast( vbrp.ItemVolume * 0 as volum_15 )
      when vbrp.ReturnItemProcessingType = 'X' or vbrp.ReturnItemProcessingType = 'A' then
      -vbrp.ItemVolume
      else
       vbrp.ItemVolume
      end                      as volum,
      @Semantics.unitOfMeasure
      vbrp.ItemVolumeUnit,
      vbrp.BusinessArea,
      vbrp.CostCenter,
      vbrp.Plant,
      vbrp.SalesGroup,
      vbrp.SalesOffice,
      vbrp.SDDocumentReason          as augru,
      vbrp.TaxRateValidityStartDate,
      vbrk.PricingDocument,
      vbrk.Country,
      vbrk.Region,
      vbrp.PricingReferenceMaterial,
      vbrp.WBSElementInternalID,
      vbrp.BillingDocumentItemInPartSgmt,
      vbrp.OrderID,
      vbrp.MaterialPricingGroup,
      cast ( '14' as wftypv )        as lftypv,
      //vbrk.bupla,
      cast ( case
      when vbrp.SalesDocument = '' then
         ''
      else
        '12'
      end as wlf_ref_type )          as ref_type,
      vbrp.SalesDocument,
      vbrp.SalesDocumentItem,
      vbrp.PricingDate,
      cast( case
      when _AreaTax.Status = 5 then vbrk.TaxDepartureCountry
      else ' '
      end as fot_tax_country ) as tax_country,
      vbrp.ServiceDocumentType,
      vbrp.ServiceDocument,
      vbrp.ServiceDocumentItem,
      cast( case
      when vbrp.ServiceDocumentType <> ' ' then '24'
      else ' '
      end as wlf_ref_type_2 )        as ref_type_2,
      vbrk.VATRegistration,
      vbrk.VATRegistrationCountry,
      vbrp.AdditionalCustomerGroup1,
      vbrp.AdditionalCustomerGroup2,
      vbrp.AdditionalCustomerGroup3,
      vbrp.AdditionalCustomerGroup4,
      vbrp.AdditionalCustomerGroup5,
      vbrp.SalesOrderCustomerGroup   as kdgrp,
      vbrp.CustomerConditionGroup1,
      vbrp.CustomerConditionGroup2,
      vbrp.CustomerConditionGroup3,
      vbrp.CustomerConditionGroup4,
      vbrp.CustomerConditionGroup5,
      vbrp.CompanyCodeCurrency,
      vbrp.ReportingCurrency,
      vbrk.BranchCode,
      vbrp.NodeID,
      cast ( case
        when vbrk.SalesDistrict <> ' '
        then vbrk.SalesDistrict
        else vbrp.SalesOrderSalesDistrict
      end as bzirk preserving type ) as bzirk,
      vbrk.InvoiceClearingStatus,
      brand.Brand                    as BRAND_ID,
      brand.BrandName                as BRAND_DESCR

}
where
      vbrk.AccountingTransferStatus =  'C'
  and vbrp.PricingRelevance         =  'X'
  and vbrp.StatisticalValueControl  =  ' '
  and vbrk.BillingDocumentCategory  <> 'B'
  and vbrk.BillingDocumentCategory  <> 'C'
  and vbrk.BillingDocumentCategory  <> 'F'
  and vbrk.BillingDocumentCategory  <> 'K'
  and tvfk.BillingDocumentIsRelevant =  'X'
