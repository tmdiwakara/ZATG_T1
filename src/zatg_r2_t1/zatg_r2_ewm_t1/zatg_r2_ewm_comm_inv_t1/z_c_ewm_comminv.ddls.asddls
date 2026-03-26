/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_C_EWM_COMMINV          ------------------------------------*
*CDS Description : Consumption View for Commercial Invoice   ------------*
*RICEF ID : EWM-F0079 - Print Commercial Invoice                         *
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Jayasri Suresh (TM6529)            |  20251007     | DS4K905207       --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
@EndUserText.label: 'Projection View for Z_R_EWM_COMMINV'
@ObjectModel.usageType:{
  serviceQuality: #X,
  sizeCategory : #M,
  dataClass    : #TRANSACTIONAL
}
@ObjectModel.semanticKey: [ 'InvoiceNo', 'InvoiceDate', 'SeqNo', 'BoeNum' ]
define root view entity Z_C_EWM_COMMINV
  provider contract transactional_query
  as projection on Z_R_EWM_COMMINV
{
  key InvoiceNo,
  key InvoiceDate,
  key SeqNo,
      BoeNum,
      ShipperName,
      ShipperAddr,
      ConsigneeName,
      ConsigneeAddrs,
      Contact,
      ContactNo,
      Shipto,
      Incoterm,
      ReforderNo,
      Article,
      ArticleDesc,
      Vpn,
      ProdRegNo,
      Coo,
      Brand,
      ExportHscode,
      ImportHscode,
      HscodeDescEn,
      HscodeDescAr,
      Barcode,
      Qty,
      SumQty,
      UnitPrice,
      TotalValAed,
      SumValAed,
      Curr,
      TotWeight,
      TotCarton,
      TotPiece,
      LastChangedAt

}
