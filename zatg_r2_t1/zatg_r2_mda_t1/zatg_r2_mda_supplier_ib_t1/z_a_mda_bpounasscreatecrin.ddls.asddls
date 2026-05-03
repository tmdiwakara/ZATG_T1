/*&---------------------------------------------------------------------*
*& Abstract entity Z_A_MDA_BPOUNASSCREATECRIN                          *
*&---------------------------------------------------------------------*
*& Title        :  Ounass Vendor Portal Inbound Interface S4 HANA
*& Item Ref     :  RICEF MDG_MDA-IB-I0007
*& Date         :  10/07/2025
*& Author       :  Sharmaan Fakhir / TM6750                            *
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& 18/06/2025   Sharmaan F    DS4K901749  Initial Development          *
*&---------------------------------------------------------------------*/

@EndUserText.label: 'Ouanss Create CR request structure'
define root abstract entity Z_A_MDA_BPOunassCreateCRIn

{
  key VendorID            : abap.char(10);
      VendorName          : abap.char(163);
      ReferenceID         : abap.char(20);
      ContactPersonName   : abap.char(81);
      Email               : abap.char(241);
      Phone               : abap.char(30);
      Fax                 : abap.char(30);
      Address             : abap.char(224);
      Country             : abap.char(3);
      City                : abap.char(40);
      State               : abap.char(3);
      PostalCode          : abap.char(10);
      IDType              : abap.char(6);
      IDNo                : abap.char(60);
      IDExpiryDate        : abap.dats;
      TaxCategory         : abap.char(4);
      TaxNo               : abap.char(20);
      DZitNo              : abap.char(20);
      ShipmentTerms       : abap.char(3);
      PaymentTerms        : abap.char(4);
      IsEFTVendor         : abap.char(10);
      InvoiceCurrencyCode : abap.cuky(5);
      RequestType         : abap.char(10);

      Bank           : composition [0..*] of Z_A_MDA_BPOunassCreateCRBankIn;
}
