/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_I_EWMPACKLIST          ------------------------------------*
*CDS Description : Interface view for Packing list           ------------*
*RICEF ID : EWM-F0079 - Print Commercial Invoice                         *
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Jayasri Suresh (TM6529)            |  20251007     | DS4K905207       --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS view for Packing list'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #M,
    dataClass: #MIXED
}
define view entity Z_I_EWMPACKLIST
  as select from zewmpacklist
{
  key invoice_no            as InvoiceNo,
  key order_no              as OrderNo,
  key from_loc              as FromLoc,
  key to_loc                as ToLoc,
      @Semantics.quantity.unitOfMeasure : 'Meins'
      tot_qty               as TotQty,
      meins                 as Meins,
      pallets               as Pallets,
      no_of_cartons         as NoOfCartons,
      @Semantics.quantity.unitOfMeasure : 'gewei'
      gross_weight          as GrossWeight,
      gewei                 as Gewei,
      @Semantics.quantity.unitOfMeasure : 'voleh'
      volum                 as Volum,
      voleh                 as Voleh,
      @Semantics.quantity.unitOfMeasure : 'meabm'
      length                as Length,
      @Semantics.quantity.unitOfMeasure : 'meabm'
      width                 as Width,
      @Semantics.quantity.unitOfMeasure : 'meabm'
      height                as Height,
      meabm                 as Meabm,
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
