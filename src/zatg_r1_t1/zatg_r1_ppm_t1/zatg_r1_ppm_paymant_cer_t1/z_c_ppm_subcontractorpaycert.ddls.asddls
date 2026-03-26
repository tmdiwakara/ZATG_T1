/*-----------------------------------------------------------*
*CDS :Consumption View Sub Con Payment Cert -----------------*
*------------------------------------------------------------*
*CDS Name : Z_C_PPM_SubContractorPayCer----------------------*
*CDS Description :Consumption View Sub Con Payment Cert------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Vidura Amarakoon (TM6532)  |  20250601  | DS4K901950--------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View Sub Con Payment Cert'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_C_PPM_SubContractorPayCert
  as projection on Z_I_PPM_SubContractorPayCert
{
  key PCNumber,
  key Project,
  key WBSElement,
  key PO,
  key POItem,
      Supplier,
      PCNotes,
      PCQC,
      @ObjectModel.text.element: [ 'Descr' ]
      @UI.textArrangement: #TEXT_ONLY
      PCStatus,
      _StatusText.Descr,
      PCCreatedDate,
      IsEnabled,
      PCCurrentApprover,
      PCLog,
      
      _ExcludeCompanyCode.IsHidden,
      /* Associations */
      _StatusText,
      _ProjectPOItem : redirected to parent Z_C_PPM_ProjectPOItem
}
