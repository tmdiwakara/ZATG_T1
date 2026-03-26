@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Project Cost Header View'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PPM_COSTREPORTHEADER
  as select from zppm_hcvr
  association [1] to I_SalesDocument      as _SalesDocument on $projection.MainContractNo = _SalesDocument.SalesDocument
  association [1] to I_BusinessUserBasic  as _QS            on $projection.ProjectQS = _QS.UserID
  association [1] to I_BusinessUserBasic  as _CreatedBy     on $projection.CreatedBy = _CreatedBy.UserID
  association [1] to I_BusinessUserBasic  as _LastChangedBy on $projection.LastChangedBy = _LastChangedBy.UserID
  association [1] to Z_I_ProjectBasicData as _Project       on $projection.ProjectNumber = _Project.ProjectInternalID
  association [1] to Z_I_PPM_REPORTSTATUS as _RptStatus     on $projection.ReportStatus = _RptStatus.ReportStatus
{

  key zhcvrnum                                                                         as ReportNumber,
  key psphi                                                                            as ProjectNumber,
  key zhcvrmon                                                                         as ReportingMonth,
      zhcvrstat                                                                        as ReportStatus,
      _RptStatus.Description                                                           as ReportStatusDesc,
      vbeln                                                                            as MainContractNo,
      businesspartner                                                                  as ClientName,
      istat                                                                            as ProjectStatus,
      bname                                                                            as ProjectManager,
      zzqc                                                                             as ProjectQS,
      zhcvrcdat                                                                        as RevisedCompletionDate,
      zhcvrdel                                                                         as DelayInDays,
      zhcvrvdat                                                                        as ValuationDate,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      zhcvrmccs                                                                        as MainContractCurrentSell,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      zhcvrtmor                                                                        as TenderMarginOnRevenue,
      zhcvrtmcp                                                                        as TenderMarginCombined_F,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      zhcvravcs                                                                        as AprvVariationCurrentSell,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      zhcvruvcs                                                                        as UnaprvVariationCurrentSell,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      zhcvrpacs                                                                        as ProjFinalAccountCurrentSell,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      zhcvrpfacs                                                                       as PotFinalAccountCurrentSell,
      zhcvrtmtp                                                                        as TenderMarginTurnkey_F,
      zhcvrtmjp                                                                        as TenderMarginJoinery_F,
      zhcvrrem                                                                         as Remarks,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      zhcvrttv                                                                         as TurnkeyTenderValue,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      zhcvrjtv                                                                         as JoineryTenderValue,
      zhcvrrem1                                                                        as RemarksFromWorkflow,
      zhcvrfdc                                                                         as FinanceDocumentNumber,
      _SalesDocument.TransactionCurrency,
      _Project.Project,
      _Project.CompanyCode,
      _Project.ProjectDescription,
      cast(left(zhcvrmon, 6) as abap.int4)                                             as YearMonth,
      (cast(left(zhcvrmon, 6) as abap.int4) - 1)                                       as YearMonth_Prev,
      (cast(left(zhcvrmon, 6) as abap.int4) + 1)                                       as YearMonth_Next,

      //Quantity Surveyor
      _QS.PersonFullName                                                               as QSPersonFullName,
      _QS._WorkplaceAddress[1: DefaultEmailAddress is not initial].DefaultEmailAddress as QSEmailAddress,

      created_by                                                                       as CreatedBy,
      created_at                                                                       as CreatedAt,
      _CreatedBy.PersonFullName                                                        as CreatedByFullName,
      last_changed_by                                                                  as LastChangedBy,
      last_changed_at                                                                  as LastChangedAt,
      _LastChangedBy.PersonFullName                                                    as LastChangedByFullName,

      _SalesDocument,
      _QS,
      _Project
}
