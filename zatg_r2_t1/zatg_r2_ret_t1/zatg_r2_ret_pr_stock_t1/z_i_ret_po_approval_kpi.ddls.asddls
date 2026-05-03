@AbapCatalog.viewEnhancementCategory: [ #NONE ]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PO Approval KPI'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType: { serviceQuality: #X, sizeCategory: #S, dataClass: #MIXED }

define view entity Z_I_RET_PO_APPROVAL_KPI

  as select from I_ProductPlantBasic as ProductPlant

  association [1] to Z_I_RET_PO_AWSR_TOT_SALE_QTY  as AwsrKpi     on  AwsrKpi.Material = $projection.Product
                                                                  and AwsrKpi.Plant    = $projection.Plant

  association [1] to Z_I_RET_PR_AWSR_EARLIEST_DATE as PostingDate on  PostingDate.Material = $projection.Product
                                                                  and PostingDate.Plant    = $projection.Plant

  association [1] to Z_I_RET_PO_WIS                as WisKpi      on  WisKpi.Material = $projection.Product
                                                                  and WisKpi.Plant    = $projection.Plant

  association [1] to Z_I_RET_PO_WOC                as WocKpi      on  WocKpi.Product = $projection.Product
                                                                  and WocKpi.Plant   = $projection.Plant

  association [1] to Z_I_RET_PO_SELL_THRU          as SellThruKpi on  SellThruKpi.Product = $projection.Product
                                                                  and SellThruKpi.Plant   = $projection.Plant

  association [1] to Z_I_RET_PO_DC_SOH             as SSohKpi     on  SSohKpi.Product = $projection.Product
                                                                  and SSohKpi.Plant   = $projection.Plant
{
  key ProductPlant.Product,
  key ProductPlant.Plant,

      @EndUserText.label: 'Average Weekly Sales Rate'
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      case when PostingDate.FirstPostingDate is not null
           then cast( (AwsrKpi.Quantity / (dats_days_between(PostingDate.FirstPostingDate, $session.system_date) / 7) ) as abap.quan(13,2) )
           else cast( AwsrKpi.Quantity / 7 as abap.quan(13,2) )
           end                                        as Awsr,

      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      cast( WisKpi.Wis as abap.quan(13,2) )           as Wis,
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      cast( WocKpi.Woc as abap.quan(13,2) )           as Woc,
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      cast( SellThruKpi.SellThru as abap.quan(13,2) ) as SellThru,
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      cast( SSohKpi.DcSoh as abap.quan(13,2) )        as SSoh,
      WocKpi.BaseUnit
}
