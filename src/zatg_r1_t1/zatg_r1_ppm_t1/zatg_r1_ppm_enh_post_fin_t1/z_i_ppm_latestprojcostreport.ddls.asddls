@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS View for Latest Project Cost Rpt'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PPM_LatestProjCostReport
  as select from Z_R_PPM_ProjectCostRptHeader
  association to Z_R_PPM_ProjectCostRptHeader  as _Report     on $projection.ReportNumber = _Report.ReportNumber
  association to Z_I_PPM_ProjectCostHeaderItem as _HeaderItem on $projection.ReportNumber = _HeaderItem.ReportNumber
  association to Z_I_PPM_ProjectCostValuation  as _Valuation  on $projection.ReportNumber = _Valuation.ReportNumber
  association to Z_I_PPM_ProjectCostItem       as _CostItem   on $projection.ReportNumber = _CostItem.ReportNumber

{
  ProjectNumber,
  max(ReportNumber) as ReportNumber,

  _Report,
  _HeaderItem,
  _Valuation,
  _CostItem
}
where
  ReportStatus <> '6'
group by
  ProjectNumber
