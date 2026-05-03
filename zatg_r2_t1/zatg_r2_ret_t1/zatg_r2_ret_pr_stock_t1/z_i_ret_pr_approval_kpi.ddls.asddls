@AbapCatalog.viewEnhancementCategory: [ #NONE ]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PR Approval KPI'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType: { serviceQuality: #X, sizeCategory: #S, dataClass: #MIXED }

define view entity z_i_ret_pr_approval_kpi

  as select from I_ProductPlantBasic as ProductPlant

  association [1] to Z_I_RET_PR_AWSR_TOT_SALE_QTY  as AwsrKpi     on  AwsrKpi.Material = $projection.Product
                                                                  and AwsrKpi.Plant    = $projection.Plant

  association [1] to Z_I_RET_PR_AWSR_EARLIEST_DATE as PostingDate on  PostingDate.Material = $projection.Product
                                                                  and PostingDate.Plant    = $projection.Plant

  association [1] to Z_I_RET_PR_WIS                as WisKpi      on  WisKpi.Material = $projection.Product
                                                                  and WisKpi.Plant    = $projection.Plant

  association [1] to Z_I_RET_PR_WOC                as WocKpi      on  WocKpi.Product = $projection.Product
                                                                  and WocKpi.Plant   = $projection.Plant

  association [1] to Z_I_RET_PR_SELL_THRU          as SellThruKpi on  SellThruKpi.Product = $projection.Product
                                                                  and SellThruKpi.Plant   = $projection.Plant

  association [1] to Z_I_RET_PR_DC_STORE_SOH       as DcSohKpi    on  DcSohKpi.Material = $projection.Product
                                                                  and DcSohKpi.Plant    = $projection.Plant

  association [1] to Z_I_RET_PR_SSOH               as SSohKpi     on  SSohKpi.Product = $projection.Product
                                                                  and SSohKpi.Plant   = $projection.Plant

{
  key ProductPlant.Product,
  key ProductPlant.Plant,

      @EndUserText.label: 'Average Weekly Sales Rate'
      case when PostingDate.FirstPostingDate is not null
           then cast( (AwsrKpi.Quantity / (dats_days_between(PostingDate.FirstPostingDate, $session.system_date) / 7)) as abap.dec(13,2) )
           else cast( ( AwsrKpi.Quantity / 7 )  as abap.dec(13,2) )
           end                                        as Awsr,

      cast( WisKpi.Wis as abap.dec(13,2) )            as Wis,
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      cast( WocKpi.Woc as abap.quan(13,2) )           as Woc,
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      cast( SellThruKpi.SellThru as abap.quan(13,2) ) as SellThru,
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      cast( DcSohKpi.Quantity as abap.quan(13,2) )    as DcSoh,
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      cast( SSohKpi.Quantity as abap.quan(13,2) )     as StoreSoh,
      WocKpi.BaseUnit
}
