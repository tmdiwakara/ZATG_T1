/*&---------------------------------------------------------------------*
*& Basic View Z_I_MDA_BPOUNASS                                         *
*&---------------------------------------------------------------------*
*& Title        :  Ounass Vendor Portal Inbound Interface S4 HANA
*& Item Ref     :  RICEF MDG_MDA-IB-I0007
*& Date         :  30/05/2025
*& Author       :  Sharmaan Fakhir / TM6750                            *
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& 18/06/2025   Sharmaan F    DS4K901749  Initial Development          *
*&---------------------------------------------------------------------*/

@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Ounass Vendor Portal'
//@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #XL,
    dataClass: #MASTER
}

define view entity Z_I_MDA_BPOunass 
as select from I_BusinessPartner as Bp

association [0..1] to Z_I_MDA_BPOunassID           as _Id     on $projection.VendorID = _Id.BusinessPartner

association [0..1] to Z_I_MDA_BPOunassRefID        as _RefId  on $projection.VendorID = _RefId.BusinessPartner

association [0..1] to Z_I_MDA_BPOunassAddr         as _Adr    on $projection.VendorID = _Adr.BusinessPartner

association [0..1] to Z_I_MDA_BPOunassTax          as _TaxNo  on $projection.VendorID = _TaxNo.BusinessPartner

association [0..1] to Z_I_MDA_BPOunassSup          as _Sup    on $projection.VendorID = _Sup.VendorID     

association [0..1] to Z_I_MDA_BPOunassContact      as _Contct on $projection.VendorID = _Contct.BusinesPartner
{
   key Bp.BusinessPartner as VendorID,
       concat_with_space(
       concat_with_space(Bp.OrganizationBPName1, 
                         Bp.OrganizationBPName2, 1), 
       concat_with_space(Bp.OrganizationBPName3,
                         Bp.OrganizationBPName4, 1),
                         1) as VendorName,
      
       _Id,
       _RefId,            
       _TaxNo,
       _Adr,
       _Sup,
       _Contct
}


