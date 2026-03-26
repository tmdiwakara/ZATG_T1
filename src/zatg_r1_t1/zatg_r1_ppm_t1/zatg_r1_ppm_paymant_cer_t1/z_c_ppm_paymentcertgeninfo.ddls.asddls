/*-----------------------------------------------------------*
*CDS-Consumption view for Payment Cert General Info----------*
*------------------------------------------------------------*
*CDS Name : Z_C_PPM_PAYMENTCERTGENINFO ----------------------*
*CDS Description : Consumption view for Payment Cert General Info----*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Vidura Amarakoon (TM6532)  |  20250601  | DS4K901950--------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS view for Payment Cert General Info'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}

define view entity Z_C_PPM_PAYMENTCERTGENINFO
  //get all projects
  as select distinct from Z_I_PPM_ProjectPOItemLink      as ProjectPOItemLink
    inner join            I_PurchaseOrderItemAPI01       as POItem                      on  ProjectPOItemLink.PurchaseOrder     = POItem.PurchaseOrder
                                                                                        and ProjectPOItemLink.PurchaseOrderItem = POItem.PurchaseOrderItem

    inner join            I_PurchaseOrderAPI01           as PO                          on PO.PurchaseOrder = POItem.PurchaseOrder

  // get supplier
    inner join            I_BusinessPartner              as BusinessPartner             on BusinessPartner.BusinessPartner = PO.Supplier
  //Get Recent PO Version
    left outer join       Z_I_PPM_PurchaseOrderVerLatest as LatestVersion               on LatestVersion.PurchaseOrder = ProjectPOItemLink.PurchaseOrder
    left outer join       I_BusPartAddress               as BusPartAddress              on BusPartAddress.BusinessPartner = PO.Supplier
    left outer join       I_Address_2                    as Address                     on Address.AddressID = BusPartAddress.AddressID

    left outer join       I_AddressEmailAddress_2        as EmailAddress                on  EmailAddress.AddressID                    = BusPartAddress.AddressID
                                                                                        and EmailAddress.EmailAddressIsCurrentDefault = 'X'
    left outer join       I_AddrCurDfltLandlinePhoneNmbr as LandlinePhoneNmbr           on LandlinePhoneNmbr.AddressID = BusPartAddress.AddressID
    left outer join       I_PurOrdScheduleLineAPI01      as ScheduleLine                on  ScheduleLine.PurchaseOrder             = ProjectPOItemLink.PurchaseOrder
                                                                                        and ScheduleLine.PurchaseOrderItem         = ProjectPOItemLink.PurchaseOrderItem
                                                                                        and ScheduleLine.PurchaseOrderScheduleLine = '0001'
    left outer join       Z_I_PurchaseOrderVersion       as Version                     on  Version.PurchaseOrder = ProjectPOItemLink.PurchaseOrder
                                                                                        and Version.Version       = LatestVersion.LatestVersion
    left outer join       Z_I_PurchaseOrderVersion       as Version0                    on  Version0.PurchaseOrder = ProjectPOItemLink.PurchaseOrder
                                                                                        and Version0.Version       = '00000000'

    left outer join       Z_I_PPM_VariationAdition       as VariationAdition            on VariationAdition.PurchaseOrder = ProjectPOItemLink.PurchaseOrder
    left outer join       Z_I_PPM_VariationOmission      as VariationOmission           on VariationOmission.PurchaseOrder = ProjectPOItemLink.PurchaseOrder
    left outer join       Z_I_PPM_LatestPaymentCert      as LatestPaymentCert           on  LatestPaymentCert.PurchaseOrder     = ProjectPOItemLink.PurchaseOrder
                                                                                        and LatestPaymentCert.PurchaseOrderItem = ProjectPOItemLink.PurchaseOrderItem
                                                                                        and LatestPaymentCert.WBSElement        = ProjectPOItemLink.WBSElement
                                                                                        and LatestPaymentCert.Project           = ProjectPOItemLink.ProjectExternalID
    left outer join       Z_I_OrderLetterOfCredit        as OrderLetterOfCredit         on  OrderLetterOfCredit.PurchaseOrder = ProjectPOItemLink.PurchaseOrder
                                                                                        and OrderLetterOfCredit.CompanyCode   = POItem.CompanyCode
    left outer join       Z_I_TrnsctnActOfLetterOfCredit as TrnsctnActOfLetterOfCredit  on  TrnsctnActOfLetterOfCredit.CompanyCode          = POItem.CompanyCode
                                                                                        and TrnsctnActOfLetterOfCredit.FinancialTransaction = OrderLetterOfCredit.FinancialTransaction
                                                                                        and TrnsctnActOfLetterOfCredit.BankGuaranteeType    = 'ADVP'
    left outer join       I_FinancialTransaction         as FinancialTransaction        on  FinancialTransaction.CompanyCode          = POItem.CompanyCode
                                                                                        and FinancialTransaction.FinancialTransaction = TrnsctnActOfLetterOfCredit.FinancialTransaction
    left outer join       Z_I_TrnsctnActOfLetterOfCredit as TrnsctnActOfLetterOfCredit2 on  TrnsctnActOfLetterOfCredit2.CompanyCode          = POItem.CompanyCode
                                                                                        and TrnsctnActOfLetterOfCredit2.FinancialTransaction = OrderLetterOfCredit.FinancialTransaction
                                                                                        and TrnsctnActOfLetterOfCredit2.BankGuaranteeType    = 'PGCO'
    left outer join       I_FinancialTransaction         as FinancialTransaction2       on  FinancialTransaction2.CompanyCode          = POItem.CompanyCode
                                                                                        and FinancialTransaction2.FinancialTransaction = TrnsctnActOfLetterOfCredit2.FinancialTransaction
    left outer join       Z_I_PPM_PurchaseDocumentItem   as PurchaseDocumentItem        on  ProjectPOItemLink.PurchaseOrder     = PurchaseDocumentItem.PurchaseOrder
                                                                                        and ProjectPOItemLink.PurchaseOrderItem = PurchaseDocumentItem.PurchaseOrderItem
    left outer join       Z_I_PPM_PurchaseDocumentHeader as PurchaseDocumentHeader      on ProjectPOItemLink.PurchaseOrder = PurchaseDocumentHeader.PurchaseOrder


    left outer join       Z_I_CndnTypeTaxClassification  as CndnTypeTaxClassification   on  CndnTypeTaxClassification.TaxCode          = PurchaseDocumentItem.TaxCode
                                                                                        and CndnTypeTaxClassification.DepartureCountry = 'AE'

    left outer join       Z_I_ConditionsItem             as ConditionsItem              on ConditionsItem.ConditionRecord = CndnTypeTaxClassification.ConditionRecord
    left outer join       Z_I_PAYMENT_TERM_DESC          as paytermDes                  on paytermDes.PaymentTerm = PO.PaymentTerms
    left outer join       Z_I_PPM_ContractInfo           as ContractInfo                on ContractInfo.PurchaseOrder = ProjectPOItemLink.PurchaseOrder
    left outer join       Z_I_PPM_ORIGINALCONTRACT       as _FirstContract              on ProjectPOItemLink.PurchaseOrder = _FirstContract.PurchaseOrder

  association        to I_User                       as User                        on  User.UserID = $session.user

  association        to I_PaymentTermsConditionsText as _PaymentTermsConditionsText on  PO.PaymentTerms = _PaymentTermsConditionsText.PaymentTerms

  association        to I_PurchaseOrderItemAPI01     as _OriginalContract           on  _OriginalContract.PurchaseOrder     = _FirstContract.PurchaseOrder
                                                                                    and _OriginalContract.PurchaseOrderItem = _FirstContract.MinPurchaseOrderItem

  association        to Z_I_PPM_PO_VARIATION         as _CntrctVariation            on  _CntrctVariation.PurchaseOrder = ProjectPOItemLink.PurchaseOrder

//  association        to Z_I_PPM_LatestPaymentCert    as _LatestPymCertificate       on  _LatestPymCertificate.PurchaseOrder     = $projection.PurchaseOrder
//                                                                                    and _LatestPymCertificate.PurchaseOrderItem = $projection.PurchaseOrderItem
//                                                                                    and _LatestPymCertificate.WBSElement        = $projection.WBSElement
//                                                                                    and _LatestPymCertificate.Project           = $projection.Project


  association [0..1] to Z_C_PPM_LatestCumulatives  as _LatestCumulatives            on  $projection.Project           = _LatestCumulatives.Project
                                                                                    and $projection.WBSElement        = _LatestCumulatives.WBSElement
                                                                                    and $projection.PurchaseOrder     = _LatestCumulatives.PurchaseOrder
                                                                                    and $projection.PurchaseOrderItem = _LatestCumulatives.PurchaseOrderItem
  association [0..*] to Z_C_PPM_PAYMENTCERTSUMMARY   as _PaymentCertSummary         on  $projection.Project           = _PaymentCertSummary.Project
                                                                                    and $projection.WBSElement        = _PaymentCertSummary.WBSElement
                                                                                    and $projection.PurchaseOrder     = _PaymentCertSummary.PurchaseOrder
                                                                                    and $projection.PurchaseOrderItem = _PaymentCertSummary.PurchaseOrderItem
{

      /*-----------------------------------------------------------------------------------*
      * WARNING !!! Only add new fields for non-UI purposes with @Consumption.hidden: true *
      *------------------------------------------------------------------------------------*/

  key ProjectPOItemLink.PurchaseOrder,
  key ProjectPOItemLink.PurchaseOrderItem,
  key ProjectPOItemLink.ProjectExternalID                                                                                                                                as Project,
  key ProjectPOItemLink.WBSElement                                                                                                                                       as WBSElement,

      //ProjectNetwork.ProjectNetwork,
      PO.Supplier                                                                                                                                                        as Supplier,
      ProjectPOItemLink.ProjectDescription,
      BusinessPartner.BusinessPartnerFullName                                                                                                                            as SupplierName,
      LatestVersion.LatestVersion                                                                                                                                        as PCVarNo,
      cast (concat_with_space(Address.HouseNumber,concat_with_space(
      Address.StreetName,concat_with_space(Address.CityName,concat_with_space(
      Address.Country,concat_with_space(Address.Region,concat_with_space(Address.PostalCode,concat_with_space(
      coalesce(EmailAddress.EmailAddress,''),coalesce(LandlinePhoneNmbr.InternationalPhoneNumber,''),1),1),1),1),1), 1), 1) as abap.char(410) )                          as PCAddr,

      POItem.PurchaseOrderItemText,
      //ScheduleLine.PerformancePeriodStartDate,
      //ScheduleLine.PerformancePeriodEndDate,

      case when LatestPaymentCert._PaymentCertificate.PerformancePeriodStartDate is null
           then  ScheduleLine.PerformancePeriodStartDate
           else LatestPaymentCert._PaymentCertificate.PerformancePeriodStartDate
      end                                                                                                                                                                as PerformancePeriodStartDate,

      case when LatestPaymentCert._PaymentCertificate.PerformancePeriodEndDate is null
           then  ScheduleLine.PerformancePeriodEndDate
           else LatestPaymentCert._PaymentCertificate.PerformancePeriodEndDate
      end                                                                                                                                                                as PerformancePeriodEndDate,
      // UAT: Removed
      //@Semantics.amount.currencyCode : 'Currency'
      //Version0.NetOrderValue
      // UAT: Removed                                                                                                                                     as PCOgVal,
      //      @Semantics.amount.currencyCode : 'Currency'
      //      cast ( ContractInfo._First.ChangeDocNewFieldValue as abap.curr(13,2)        )                                                                                      as PCOgVal,

      @Semantics.amount.currencyCode : 'Currency'
      _OriginalContract.NetAmount                                                                                                                                        as PCOgVal,
      //Version0.Currency,
      //      @Semantics.amount.currencyCode : 'Currency'
      //      VariationAdition.VariationAdition                                                                                                                           as PCVarAd,

      // UAT: Removed
      //      @Semantics.amount.currencyCode : 'Currency'
      //      coalesce($projection.PCTotVal,cast('0.00' as abap.curr( 13, 2 )) )      - coalesce( $projection.PCOgVal ,  cast('0.00' as abap.curr( 13, 2 )))                     as PCVarAd,

      @Semantics.amount.currencyCode : 'Currency'
      //    Prd : Change in logic for Variation Adition calculation in Payment Certificate Creation 2026-06-12
      _CntrctVariation.ContractVariationAmount                                                                                                                           as PCVarAd,
      //      coalesce(PO.PurgReleaseTimeTotalAmount,cast('0.00' as abap.curr( 13, 2 )) )      - coalesce( $projection.PCOgVal ,  cast('0.00' as abap.curr( 13, 2 )))            as PCVarAd,
      //

      @Semantics.amount.currencyCode : 'Currency'
      VariationOmission.VariationOmission                                                                                                                                as PCVarOm,
      //      @Semantics.amount.currencyCode : 'Currency'
      //      coalesce($projection.PCOgVal,cast('0.00' as abap.curr( 13, 2 ))) +  coalesce($projection.PCVarAd,cast('0.00' as abap.curr( 13, 2 )) )
      //      - coalesce( $projection.PCVarOm ,  cast('0.00' as abap.curr( 13, 2 )))                                                                                      as PCTotVal,
      //UAT: Removed
      //      @Semantics.amount.currencyCode : 'Currency'
      //      cast ( ContractInfo._Last.ChangeDocNewFieldValue as abap.curr(13,2)        )                                                                                       as PCTotVal,
      @Semantics.amount.currencyCode : 'Currency'
      PO.PurgReleaseTimeTotalAmount                                                                                                                                      as PCTotVal,


      @ObjectModel.text.element: ['PaymentTermsConditionDesc']
      @UI.textArrangement: #TEXT_ONLY
      PO.PaymentTerms                                                                                                                                                    as PCPayTerm,
      ProjectPOItemLink.WBSDescription                                                                                                                                   as WBSDescription,
      case when FinancialTransaction.TermEndDate is null then LatestPaymentCert._PaymentCertificate.PCAdvPayBngD else FinancialTransaction.TermEndDate  end              as PCAdvPayBngD,

      case when FinancialTransaction2.TermEndDate is null then LatestPaymentCert._PaymentCertificate.PCPaySecD else FinancialTransaction2.TermEndDate  end               as PCPaySecD,

      @Semantics.amount.currencyCode : 'Currency'
      case when TrnsctnActOfLetterOfCredit.CreditAmt is null then LatestPaymentCert._PaymentCertificate.PCPaySec else TrnsctnActOfLetterOfCredit.CreditAmt  end          as PCPaySec,

      @Semantics.amount.currencyCode : 'Currency'
      case when TrnsctnActOfLetterOfCredit2.CreditAmt is null then LatestPaymentCert._PaymentCertificate.PCPerBnk else TrnsctnActOfLetterOfCredit2.CreditAmt  end        as PCPerBnk,


      // Initial Status
      cast ( '1'  as zppmpcstatus )                                                                                                                                                          as PCStatus,
      // Set the User as Surveyor

      User.UserDescription                                                                                                                                               as PCQc,
      //$session.user                                                                                                                                               as PCQc,

      // Set default currency
      PO.DocumentCurrency                                                                                                                                                as DocumentCurrency,
      PO.DocumentCurrency                                                                                                                                                as Currency,

      $session.user_date                                                                                                                                                 as PCCrtd,
      // For Creating, get Previous Cumulative Values from Latest Payment Certificate
      @Semantics.amount.currencyCode: 'Documentcurrency'
      case when LatestPaymentCert._PaymentCertificate.PCPcOgWip is null then $projection.PCOgVal else LatestPaymentCert._PaymentCertificate.PCPcOgWip end                as PCPcOgWip,
      //      @semantics.amount.currencycode: 'documentcurrency'
      //      case when latestpaymentcert._paymentcertificate.pcpcogvad is null then $projection.pcvarad else latestpaymentcert._paymentcertificate.pcpcogvad end         as pcpcogvad,
      //      @semantics.amount.currencycode: 'documentcurrency'
      //      case when latestpaymentcert._paymentcertificate.pcpcogvom is null then $projection.pcvarom else latestpaymentcert._paymentcertificate.pcpcogvom end         as pcpcogvom,

      @Semantics.amount.currencyCode: 'Documentcurrency'
      case when LatestPaymentCert._PaymentCertificate.PCPcOgVad is null then cast('0.00' as abap.curr( 13, 2 )) else LatestPaymentCert._PaymentCertificate.PCPcOgVad end as PCPcOgVad,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      case when LatestPaymentCert._PaymentCertificate.PCPcOgVom is null then cast('0.00' as abap.curr( 13, 2 )) else LatestPaymentCert._PaymentCertificate.PCPcOgVom end as PCPcOgVom,

      @Semantics.amount.currencyCode: 'Documentcurrency'
      LatestPaymentCert._PaymentCertificate.PCPcOgMtOn,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      LatestPaymentCert._PaymentCertificate.PCPcOgMtRec,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      LatestPaymentCert._PaymentCertificate.PCPcOgAdvPy,
      @Semantics.amount.currencyCode: 'Documentcurrency'
      LatestPaymentCert._PaymentCertificate.PCPcOgAdvRec,

      //Retention Percentage

      division( cast ( PurchaseDocumentItem.RetentionPct  as abap.dec(5,2)), 100,2)                                                                                      as RETPC,
      PurchaseDocumentHeader.RetentionInd                                                                                                                                as RETTP,

      //Tax Pct
      division( cast (division( cast ( ConditionsItem.ConditionAmount as abap.dec(11,5)), 10,5) as abap.dec(11,5)),100,5)                                                as TAXPCT,

      //Pewvious Payment Certificate Checkboxes

      LatestPaymentCert._PaymentCertificate.PCCrTpl,
      LatestPaymentCert._PaymentCertificate.PCWrkCpm,
      LatestPaymentCert._PaymentCertificate.PCAdvPayChq,
      LatestPaymentCert._PaymentCertificate.PCAdvPayBng,
      LatestPaymentCert._PaymentCertificate.PCPaymenB2B,
      LatestPaymentCert._PaymentCertificate.PCPaymenUrg,

      LatestPaymentCert._PaymentCertificate.ATSSubconNo,
      LatestPaymentCert._PaymentCertificate.ProfessionalIndemnity,

      LatestPaymentCert._PaymentCertificate.WorkmenCompExpiryDate,
      LatestPaymentCert._PaymentCertificate.ProfessionalIndemExpiryDate,
      LatestPaymentCert._PaymentCertificate.ChequeExpiryDate,
      LatestPaymentCert._PaymentCertificate.BankGuaranteeExpiryDate,

      _PaymentTermsConditionsText.PaymentTermsConditionDesc,

      @Consumption.hidden: true
      paytermDes.PaymentTermDescription

      //_LatestCumulatives,
      //_PaymentCertSummary
     // _LatestPymCertificate


}
//where
//     AccountAssignment.WBSElementInternalID_2 is not initial
//  or AccountAssignment.ProjectNetwork         is not initial

//where
//  ProjectPOItemLink.PurchaseOrder is not null
