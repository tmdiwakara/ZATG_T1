@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Excel Template for Replenishment Excel'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_REPLENISHMENT_EXCEL
  as select from zotc_replnish
{
      @EndUserText.label  : 'Store ID'
  key store_id            as StoreId,
      @EndUserText.label  : 'Varriant material number'
  key variant_material    as VariantMaterial,
      @EndUserText.label  : 'Plant-Specific Material Status'
      material_status     as MaterialStatus,
      @EndUserText.label  : 'Purchasing Group'
      purgrp              as Purgrp,
      @EndUserText.label  : 'Unit of issue'
      unitofissue         as Unitofissue,
      @EndUserText.label  : 'RP Type'
      rp_type             as RpType,
      @EndUserText.label  : 'MRP Controller'
      mrpcontroller       as Mrpcontroller,
      @EndUserText.label  : 'Planned Delivery Time in Days'
      plandeliveryday     as Plandeliveryday,
      @EndUserText.label  : 'Period Indicator'
      periodind           as Periodind,
      @EndUserText.label  : 'Lot Sizing Procedure Materials Planning'
      lotsize_proc        as LotsizeProc,
      @EndUserText.label  : 'Special procurement type '
      specialprocuretype  as Specialprocuretype,
      @EndUserText.label  : 'Reorder point'
      reorder_point       as ReorderPoint,
      @EndUserText.label  : 'Safety stock'
      safety_stock        as SafetyStock,
      @EndUserText.label  : 'Checking Group for Availability Check'
      groupavailcheck     as Groupavailcheck,
      @EndUserText.label  : 'Source of Supply '
      srcofsupply         as Srcofsupply,
      @EndUserText.label  : 'Indicator:"auto purchase order allowed'
      indiautopoallow     as Indiautopoallow,
      @EndUserText.label  : 'Indicator: Source list requirement'
      indsrclist          as Indsrclist,
      @EndUserText.label  : 'Consumption mode'
      consumptionmode     as Consumptionmode,
      @EndUserText.label  : 'Consumption period: backward'
      consumptionperback  as Consumptionperback,
      @EndUserText.label  : 'Consumption period: forward'
      consumptionperfor   as Consumptionperfor,
      @EndUserText.label  : 'MRP Group'
      mrpgrp              as Mrpgrp,
      @EndUserText.label  : 'Negative stocks allowed in plant '
      negstockallow       as Negstockallow,
      @EndUserText.label  : 'Planning Cycle'
      plancycle           as Plancycle,
      @EndUserText.label  : 'Rounding Profile'
      roundingprofile     as Roundingprofile,
      @EndUserText.label  : 'Planning Strategy Group'
      planstrategygrp     as Planstrategygrp,
      @EndUserText.label  : 'Distributi profile of material in plant'
      distributionprofile as Distributionprofile,
      @EndUserText.label  : 'Target stock'
      target_stock        as TargetStock,
      @EndUserText.label  : 'Minimum target stock'
      min_target_stock    as MinTargetStock,
      @EndUserText.label  : 'Maximum target stock'
      max_target_stock    as MaxTargetStock,
      @EndUserText.label  : 'Target range of coverage'
      target_range        as TargetRange
}
