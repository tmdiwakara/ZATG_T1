/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_I_RTR_CUSTOMER_STMT----------------------------*
*CDS Description : Customer Statement Details----------------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Zuber Khan (TM6533) 20250408--------DS4K901387--------------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Customer Statement Details'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}

define view entity Z_I_RTR_CUSTOMER_STMT
  as select distinct from I_JournalEntry             as bkpf
    left outer join       I_OperationalAcctgDocItem  as bseg      on(
           bkpf.CompanyCode            = bseg.CompanyCode
           and bkpf.FiscalYear         = bseg.FiscalYear
           and bkpf.AccountingDocument = bseg.AccountingDocument
         )
    left outer join       I_BillingDocumentItemBasic as vbrp      on(
           vbrp.BillingDocument = bseg.BillingDocument
         )
    left outer join       I_SalesDocument            as vbak      on(
           vbak.SalesDocument = vbrp.SalesDocument
         )
  //Sometimes first BSEG line is not the line with WBSElement
  //So we need to go looking for it - TJ
    left outer join       I_OperationalAcctgDocItem  as bseg_wbs  on(
       bkpf.CompanyCode                  =  bseg_wbs.CompanyCode
       and bkpf.FiscalYear               =  bseg_wbs.FiscalYear
       and bkpf.AccountingDocument       =  bseg_wbs.AccountingDocument
       and bseg_wbs.WBSElementInternalID is not null
       and bseg_wbs.WBSElementInternalID <> '00000000'
     )
    left outer join       Z_I_RTR_WBS_ELEMENTS       as prps      on(
           prps.pspnr     = bseg_wbs.WBSElementInternalID
           and prps.Pbukr = bseg_wbs.CompanyCode
         )
    inner join            I_CompanyCode              as compcode  on(
       compcode.CompanyCode = bkpf.CompanyCode
     )
    inner join            I_Customer                 as kna1      on(
           kna1.Customer = bseg.Customer
         )

    left outer join       Z_I_CSTSTMT_BSID_T2        as BSID_FCSL on(
      BSID_FCSL.CompanyCode        = bkpf.CompanyCode
      and BSID_FCSL.Customer       = bseg.Customer
      and BSID_FCSL.DocumentNumber = bkpf.AccountingDocument
      and BSID_FCSL.FiscalYear     = bkpf.FiscalYear
    )

  //      2025-05-31 - TJ - Added with FUT found bugs
  //Though it looks odd, this association is unavoidable because requirement dictates we take profit center
  //from any BSEG line we have, even if it is not the exact AccountType we are dealing with right now
  // E.g. we are going for AccountType = 'D' and it doesn't have a profit center, but 'S' has
  //      in such a case, we are jumping to that line 'just' for profit center fetch
  //association [0..1] to I_OperationalAcctgDocItem as _bseg_pr    on(
  //     bkpf.CompanyCode            =  _bseg_pr.CompanyCode
  //     and bkpf.FiscalYear         =  _bseg_pr.FiscalYear
  //     and bkpf.AccountingDocument =  _bseg_pr.AccountingDocument
  //     and _bseg_pr.ProfitCenter   is not null
  //     and _bseg_pr.ProfitCenter   <> ''
  //   )

  //      2025-05-31 - TJ - Added with FUT found bugs
  //Though it looks odd, this association is unavoidable because requirement dictates we take purch order
  //from any BSEG line we have, even if it is not the exact AccountType we are dealing with right now
  // E.g. we are going for AccountType = 'D' and it doesn't have a purch order, but 'S' has
  //      in such a case, we are jumping to that line 'just' for purch order fetch
  association [0..1] to I_OperationalAcctgDocItem as _bseg_po    on(
       bkpf.CompanyCode                =  _bseg_po.CompanyCode
       and bkpf.FiscalYear             =  _bseg_po.FiscalYear
       and bkpf.AccountingDocument     =  _bseg_po.AccountingDocument
       and _bseg_po.PurchasingDocument is not null
       and _bseg_po.PurchasingDocument <> ''
     )

  //      2025-05-31 - TJ - Adding ContractBasic
  association [0..1] to Z_I_RECONTRACTBASIC       as _vicncn     on(
        bseg.CompanyCode       = _vicncn.CompanyCode
        and bseg.AssetContract = _vicncn.RealEstateContract
      )

  //Second Visit to BSEG but this time going through BSEG-REBZG (Original Invoice)
  //And doubling back into BSEG to pick SKFBT (Change mentioned on 05/31) 0 TJ
  association [1]    to I_OperationalAcctgDocItem as _bseg_rebzg on(
    bkpf.CompanyCode                               = _bseg_rebzg.CompanyCode
    and bkpf.FiscalYear                            = _bseg_rebzg.FiscalYear
    and bseg.InvoiceReference                      = _bseg_rebzg.AccountingDocument
    and _bseg_rebzg.CashDiscountAbsoluteBaseAmount > 0
  )

  //Contract and Description logic change on 06/02
  association [1]    to I_OperationalAcctgDocItem as _bseg_projk on(
    bkpf.CompanyCode                     = _bseg_projk.CompanyCode
    and bkpf.FiscalYear                  = _bseg_projk.FiscalYear
    and bseg.InvoiceReference            = _bseg_projk.AccountingDocument
    and _bseg_projk.FinancialAccountType = 'S'
  )

{
  key bkpf.CompanyCode                                as CompanyCode,
  key bkpf.FiscalYear                                 as FiscalYear,
  key bkpf.AccountingDocument                         as DocumentNumber,
  key bseg.AccountingDocumentItem                     as DocumentItem, //Added for IST3 Defect#3-12744 on 10/03/2025 by Zuber Khan
      bseg.Customer                                   as AccountNumber,
      bseg.FinancialAccountType                       as AccountType,
      bseg.AccountingDocumentType                     as AccountingDocumentType,
      bkpf.PostingDate                                as PostingDate,
      bseg.DocumentDate                               as DocumentDate,
      //_bseg_pr.ProfitCenter                           as ProfitCenter,
      bseg.NetDueDate                                 as DueDate,
      _bseg_po.PurchasingDocument                     as PurchasingDocument,
      bseg.TransactionCurrency                        as Currency,
      bseg.FunctionalCurrency                         as FunctionalCurrency,
      @DefaultAggregation: #SUM
      @Semantics: { amount : {currencyCode: 'Currency'} }
      bseg.AmountInFunctionalCurrency                 as Functional_Amount,
      //BSID_FCSL.AmountInFuncCurcy                     as Functional_Amount,
      @DefaultAggregation: #SUM
      @Semantics: { amount : {currencyCode: 'Currency'} }
      bseg.AmountInTransactionCurrency                as Transaction_Amount,
      //kna1.CustomerFullName as CustomerName,
      kna1.BPCustomerFullName                         as CustomerName,
      compcode.CompanyCodeName                        as CompanyName,
      vbrp.BillingDocument                            as BillingDocument,
      vbrp.SalesDocument                              as SalesDocument,

      //------------------------------------------------------------------------------//
      //Changed as requested later by Dilan - 06/09 - TJ
      //------------------------------------------------------------------------------//
      //      cast(vbrp.WBSElementInternalID as zdepspnr) as Contract,
      //      prps.Postu                                  as ContractDescription,
      cast(bseg_wbs.WBSElementInternalID as zdepspnr) as Contract,
      prps.Post1                                      as ContractDescription,
      //------------------------------------------------------------------------------//
      vbak.CustomerReference                          as Remarks,
      _vicncn.RealEstateContract,
      _vicncn.REContractName,
      @Aggregation.default: #SUM
      @Semantics: { amount : {currencyCode: 'Currency'} }
      _bseg_rebzg.CashDiscountAbsoluteBaseAmount      as REBZG_Amount,
      bseg.DebitCreditCode,
      bseg.InvoiceReference, //Added for on 31.10.2025 by Zuber Khan
      bseg.SpecialGLCode,
      bseg.SpecialGLTransactionType,
      @Semantics: { amount : {currencyCode: 'Currency'} }
      bseg.AbsoluteAmountInCoCodeCrcy,
      bseg.DueCalculationBaseDate,
      bseg._AccountingDocumentTypeText[ Language = $session.system_language ].AccountingDocumentTypeName,
      bkpf.DocumentReferenceID
      //bseg._AccountingDocumentTypeText[ Language = $session.system_language ].AccountingDocumentTypeName,
      //***Start of Addition for IST3 Defect#3-13325 on 11/19/2025 by Zuber Khan***
      //_bseg_pr._ProfitCenterText[ Language = $session.system_language ].ProfitCenterName
      //***End of Addition for IST3 Defect#3-13325 on 11/19/2025 by Zuber Khan***

}
where
      bseg.ClearingJournalEntry       =  ''
  and bseg.AccountingDocumentCategory <> 'D'
  and bseg.AccountingDocumentCategory <> 'M'
  and bseg.SpecialGLCode              <> 'F' //Added for on 31.10.2025 by Zuber Khan
