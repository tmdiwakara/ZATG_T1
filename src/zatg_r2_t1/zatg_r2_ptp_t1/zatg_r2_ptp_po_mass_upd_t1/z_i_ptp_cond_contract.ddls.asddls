/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_I_PTP_COND_CONTRACT  --------------------------------------*
*CDS Description : Condition Contract Root View -------------------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*A.A. Vidura                        |  20251026     | DS4K905788        --*
*Description : Root view for Condition Contract Price Upload/Download ---*
*------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ObjectModel.usageType:{
  serviceQuality: #B,
  sizeCategory: #L,
  dataClass: #TRANSACTIONAL
}
@EndUserText.label: 'Condition Contract Root View'
@Metadata.allowExtensions: true
define root view entity Z_I_PTP_COND_CONTRACT
  as select from I_ConditionContract as CC
{
      // Key fields
      @EndUserText.label: 'Condition Contract'
  key CC.ConditionContract,
      
      // Header fields from FSD Template
      @EndUserText.label: 'Vendor'
      CC.Supplier,
      
      @EndUserText.label: 'Valid From'
      CC.CndnContrValidFrom,
      
      @EndUserText.label: 'Valid To'
      CC.CndnContrValidTo,
      
      @EndUserText.label: 'Purchase Organization'
      CC.PurchasingOrganization,
      
      @EndUserText.label: 'Purchase Group'
      CC.PurchasingGroup,
      
      @EndUserText.label: 'Company Code'
      CC.CompanyCode,
      
      @EndUserText.label: 'Contract Type'
      CC.CndnContrType,
      
      @EndUserText.label: 'Customer'
      CC.Customer,
      
      @EndUserText.label: 'Currency'
      CC.CndnContrCurrency,
      
      // Status and audit fields
      @EndUserText.label: 'Is Inactive'
      CC.CndnContrIsInactive,
      
      @EndUserText.label: 'Created By'
      CC.CreatedByUser,
      
      @EndUserText.label: 'Created On'
      CC.CreationDate,
      
      @EndUserText.label: 'Changed By'
      CC.LastChangedByUser,
      
      @EndUserText.label: 'Changed On'
      CC.LastChangedDate
}
