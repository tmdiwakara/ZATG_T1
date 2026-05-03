/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_R_EWM_PACKLIST       --------------------------------------*
*CDS Description :Root View for Packlist                     ------------*
*RICEF ID : EWM-F0079 - Print Commercial Invoice                         *
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Jayasri Suresh (TM6529)            |  20251007     | DS4K905207       --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: '##GENERATED ZEWMPACKLIST'
@ObjectModel.usageType:{
  serviceQuality: #A,
  sizeCategory : #XXL,
  dataClass    : #TRANSACTIONAL
}
define root view entity Z_R_EWM_PACKLIST
  as select from zewmpacklist as packlist
{
  key invoice_no            as InvoiceNo,
  key order_no              as OrderNo,
  key from_loc              as FromLoc,
  key to_loc                as ToLoc,
      @Semantics.quantity.unitOfMeasure: 'Meins'
      tot_qty               as TotQty,
      meins                 as Meins,
      pallets               as Pallets,
      no_of_cartons         as NoOfCartons,
      @Semantics.quantity.unitOfMeasure: 'Gewei'
      gross_weight          as GrossWeight,
      gewei                 as Gewei,
      @Semantics.quantity.unitOfMeasure: 'Voleh'
      volum                 as Volum,
      voleh                 as Voleh,
      @Semantics.quantity.unitOfMeasure: 'Meabm'
      length                as Length,
      @Semantics.quantity.unitOfMeasure: 'Meabm'
      width                 as Width,
      @Semantics.quantity.unitOfMeasure: 'Meabm'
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
