/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_I_OTC_RETORD_EXCEL  --------------------------------------*
*CDS Description : RETORD Excel Form Template               ------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Venkataramrieddy V (TM6955)   |  20250721     |      --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/

@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Return Order Excel'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_RETORD_EXCEL
  as select from zretord
{
      @EndUserText.label: '*Record Number'
  key vbeln,
      @EndUserText.label: '*Sales Order Type'
  key auart,
      @EndUserText.label: 'Sales Organization'
  key vkorg,
      @EndUserText.label: 'Distribution Channel'
  key vtweg,
      @EndUserText.label: 'Sold-To Party'
      kunnr,
      @EndUserText.label: 'Customer Reference'
      bstnk,
      @EndUserText.label: 'Order Reason'
      augru,
      @EndUserText.label: 'SAP Materila Number'
      matnr,
      @EndUserText.label: 'Barcode Material'
      bcmatnr,
      @EndUserText.label: 'Vendor Part Number'
      venpatnum,
      @EndUserText.label: 'Colour Description'
      color_desc,
      @EndUserText.label: 'Size Description'
      size_desc,
      @Semantics.quantity.unitOfMeasure: 'uom'
      @EndUserText.label: 'Quantity'
      quantity,
      @EndUserText.label: 'Plant'
      plant,
      @EndUserText.label: 'Invoice Number'
      vgbel,
      @EndUserText.label: 'Item No'
      vgpos,
      @EndUserText.label: 'Return Reason'
      retreason,
      @EndUserText.label: 'Fu Code'
      fucode,
      @EndUserText.label: 'Uom'
      uom


}
