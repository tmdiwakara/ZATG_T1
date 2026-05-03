@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS View for Previous Project Cost Rpt'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PPM_PrevProjectCostReport as select from Z_R_PPM_ProjectCostRptHeader as Rpt
left outer join Z_R_PPM_ProjectCostRptHeader as PrevReport on Rpt.ProjectNumber = PrevReport.ProjectNumber and PrevReport.ReportNumber < Rpt.ReportNumber 

association to Z_R_PPM_ProjectCostRptHeader as _Report on $projection.ReportNumber = _Report.ReportNumber
association to Z_I_PPM_ProjectCostHeaderItem as _HeaderItem on $projection.ReportNumber = _HeaderItem.ReportNumber
association to Z_I_PPM_ProjectCostValuation as _Valuation on $projection.ReportNumber = _Valuation.ReportNumber
association to Z_I_PPM_ProjectCostItem as _CostItem on $projection.ReportNumber = _CostItem.ReportNumber

{
    Rpt.ProjectNumber,
    Rpt.ReportNumber as ReportNumber,
    max(PrevReport.ReportNumber) as PrevReportNumber,
    
    _Report,
    _HeaderItem,
    _Valuation,
    _CostItem
    
}
where Rpt.ReportStatus <> '6'
group by Rpt.ReportNumber, Rpt.ProjectNumber
