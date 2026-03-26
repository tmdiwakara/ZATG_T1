@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root View for Project Cost Report Header'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PPM_PROJECTCOSTRPTHEADER
  as select from zppm_hcvr
{

  key    zhcvrnum        as ReportNumber,
  key    psphi           as ProjectNumber,
  key    zhcvrmon        as ReportingMonth,
         zhcvrstat       as ReportStatus,
         vbeln           as MainContractNo,
         businesspartner as ClientName,
         istat           as ProjectStatus,
         bname           as ProjectManager,
         zzqc            as ProjectQS,
         zhcvrcdat       as RevisedCompletionDate,
         zhcvrdel_2      as DelayInDays,
         zhcvrvdat       as ValuationDate,
         @Semantics.amount.currencyCode: 'TransactionCurrency'
         zhcvrmccs       as MainContractCurrentSell,
         @Semantics.amount.currencyCode: 'TransactionCurrency'
         zhcvrtmor       as TenderMarginOnRevenue,
         zhcvrtmcp_2     as TenderMarginCombined_F,
         @Semantics.amount.currencyCode: 'TransactionCurrency'
         zhcvravcs       as AprvVariationCurrentSell,
         @Semantics.amount.currencyCode: 'TransactionCurrency'
         zhcvruvcs       as UnaprvVariationCurrentSell,
         @Semantics.amount.currencyCode: 'TransactionCurrency'
         zhcvrpacs       as ProjFinalAccountCurrentSell,
         @Semantics.amount.currencyCode: 'TransactionCurrency'
         zhcvrpfacs      as PotFinalAccountCurrentSell,
         zhcvrtmtp_2     as TenderMarginTurnkey_F,
         zhcvrtmjp_2     as TenderMarginJoinery_F,
         zhcvrrem        as Remarks,
         @Semantics.amount.currencyCode: 'TransactionCurrency'
         zhcvrttv        as TurnkeyTenderValue,
         @Semantics.amount.currencyCode: 'TransactionCurrency'
         zhcvrjtv        as JoineryTenderValue,
         itemreport      as ItemReport,
         waerk           as TransactionCurrency,

         @Semantics.user.createdBy: true
         created_by      as CreatedBy,
         @Semantics.systemDateTime.createdAt: true
         created_at      as CreatedAt,
         @Semantics.user.lastChangedBy: true
         last_changed_by as LastChangedBy,
         @Semantics.systemDateTime.lastChangedAt: true
         last_changed_at as LastChangedAt


}

//where zhcvrnum = '0100005151'
