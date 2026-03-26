/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_I_EWMCOMMINV           ------------------------------------*
*CDS Description : Interface view for Commercial Invoice     ------------*
*RICEF ID : EWM-F0079 - Print Commercial Invoice                         *
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Jayasri Suresh (TM6529)            |  20251007     | DS4K905207       --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS View for commerical invoice'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #M,
    dataClass: #MIXED
}
define view entity Z_I_EWMCOMMINV
  as select from zewmcomminv
{
  key invoice_no            as InvoiceNo,
  key invoice_date          as InvoiceDate,
  key seq_no                as SeqNo,
      boe_num               as BoeNum,
      shipper_name          as ShipperName,
      shipper_addr          as ShipperAddr,
      consignee_name        as ConsigneeName,
      consignee_addrs       as ConsigneeAddrs,
      contact               as Contact,
      contact_no            as ContactNo,
      shipto                as Shipto,
      incoterm              as Incoterm,
      reforder_no           as ReforderNo,
      article               as Article,
      article_desc          as ArticleDesc,
      vpn                   as Vpn,
      prod_reg_no           as ProdRegNo,
      coo                   as Coo,
      brand                 as Brand,
      export_hscode         as ExportHscode,
      import_hscode         as ImportHscode,
      hscode_desc_en        as HscodeDescEn,
      hscode_desc_ar        as HscodeDescAr,
      barcode               as Barcode,
      qty                   as Qty,
      sum_qty               as SumQty,
      @Semantics.amount.currencyCode : 'Curr'
      unit_price            as UnitPrice,
      @Semantics.amount.currencyCode : 'Curr'
      total_val_aed         as TotalValAed,
      @Semantics.amount.currencyCode : 'Curr'
      sum_val_aed           as SumValAed,
      curr                  as Curr,
      tot_weight            as TotWeight,
      tot_carton            as TotCarton,
      tot_piece             as TotPiece,
      @Semantics.user.createdBy: true
      created_by            as CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      created_at            as CreatedAt,
      @Semantics.user.localInstanceLastChangedBy: true
      last_changed_by       as LastChangedBy,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      last_changed_at       as LastChangedAt,
      @Semantics.systemDateTime.lastChangedAt: true
      local_last_changed_at as LocalLastChangedAt
}
