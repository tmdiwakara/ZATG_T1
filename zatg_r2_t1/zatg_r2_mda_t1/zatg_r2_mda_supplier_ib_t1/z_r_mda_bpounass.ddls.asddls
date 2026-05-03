/*&---------------------------------------------------------------------*
*& Root View Z_R_MDA_BPOUNASS                                          *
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
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #XL,
    dataClass: #MASTER
}
define root view entity Z_R_MDA_BPOunass
  as select from Z_I_MDA_BPOunass as Bp

  composition [0..*] of Z_I_MDA_BPOunassBank as _Bank
{
      //BP fields
  key Bp.VendorID,
      Bp.VendorName,
      _RefId.IDNo as ReferenceID,

      //Contact fields
      _Contct.ContactPersonName,

      //Address fields
      _Adr.Email,
      _Adr.Phone,
      _Adr.Fax,
      _Adr.Address,
      _Adr.Country,
      _Adr.City,
      _Adr.State,
      _Adr.PostalCode,

      //ID fields - Assumption only 1 Key ID type
      _Id.IDType,
      _Id.IDNo,
      _Id.IDExpiryDate,

      //Tax Number fields
      //Tax Type --> 'SA1' is specific to Saudi Arabia
      _TaxNo.BPTaxType                                  as TaxCategory,
      case when _TaxNo.BPTaxType <> 'SA1'
           then _TaxNo.BPTaxNumber
           else ''
           end                                          as TaxNo,

      case when _TaxNo.BPTaxType = 'SA1'
           then _TaxNo.BPTaxNumber
           else ''
           end                                          as DZitNo,

      //Supplier fields
      _Sup.ShipmentTerms,
      _Sup.PaymentTerms,
      _Sup.IsEFTVendor,
      _Sup.InvoiceCurrencyCode,
      
      //request field to identify request type i.e. create, change, extension 
      cast( '' as abap.char(10) ) as RequestType,

      _Bank
}
