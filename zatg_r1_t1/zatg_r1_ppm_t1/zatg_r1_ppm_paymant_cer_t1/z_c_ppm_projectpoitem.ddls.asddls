/*-----------------------------------------------------------*
*CDS : Consumption View for Project PO Item -----------------*
*------------------------------------------------------------*
*CDS Name : Z_C_PPM_ProjectPOItem ---------------------------*
*CDS Description :Consumption View for Project PO Item-------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Vidura Amarakoon (TM6532)  |  20250601  | DS4K901950--------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for Project PO Item'
@Metadata.ignorePropagatedAnnotations: false
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_C_PPM_ProjectPOItem
  provider contract transactional_query
  as projection on Z_R_PPM_ProjectPOItem
{
  key PO,
  key POItem,
  key Project,
  key WBSElement,
      //@Aggregation.default:#SUM
      @Semantics.amount.currencyCode:'DocumentCurrency'
      POValue,
      Description,
      Status,
      DocumentCurrency,
      Supplier,
      WBSDescription,
      LatestVersion,
      @Semantics.amount.currencyCode:'DocumentCurrency'
      OpenAmount,
      LatestPCStatus,
      LatestPCNumber,
      _ExcludeCompanyCode.IsHidden,

      /* Associations */
      _SubContractorPayCert : redirected to composition child Z_C_PPM_SubContractorPayCert
}
