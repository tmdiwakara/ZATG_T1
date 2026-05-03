/*-----------------------------------------------------------*
*CDS : Root View for PC Type --------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_R_PPM_ProjectPOItem ---------------------------*
*CDS Description :Root View for Project PO Item--------------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Vidura Amarakoon (TM6532)  |  20250601  | DS4K901950--------*
*Description : Initial Development --------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root View for Project PO Item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{dataClass: #MIXED,serviceQuality: #X,sizeCategory: #S}
define root view entity Z_R_PPM_ProjectPOItem
  as select distinct from Z_I_PPM_ProjectPOItemLink      as ProjectPOItemLink
    inner join            I_PurchaseOrderItemAPI01       as POItem                    on  ProjectPOItemLink.PurchaseOrder     = POItem.PurchaseOrder
                                                                                      and ProjectPOItemLink.PurchaseOrderItem = POItem.PurchaseOrderItem

    inner join            I_PurchaseOrderAPI01           as PO                        on PO.PurchaseOrder = POItem.PurchaseOrder

    inner join            Z_I_PPM_PO_TOTAL_VALUE         as POValue                   on POValue.PurchaseOrder = POItem.PurchaseOrder

  //  I_PurchaseOrderAPI01           as PO
  //  //I_Product as Product
  //  //left outer join I_PurchaseOrderAPI01           as PO on 1 = 1
  //    left outer join I_PurchaseOrderItemAPI01       as POItem            on PO.PurchaseOrder = POItem.PurchaseOrder
  //    left outer join I_PurOrdAccountAssignmentAPI01 as AccountAssignment on AccountAssignment.PurchaseOrder = POItem.PurchaseOrder
  //    left outer join I_WBSElementData_2             as WBS               on WBS.WBSElementInternalID = AccountAssignment.WBSElementInternalID_2
  //    left outer join Z_I_ProjectBasicData           as ProjectBasicData  on WBS.ProjectInternalID = ProjectBasicData.ProjectInternalID
    left outer join       I_Supplier                     as Supplier                  on PO.Supplier = Supplier.Supplier

  //    left outer join Z_I_ProjectNetworkBasicData    as Project           on Project.WBSElementInternalID = AccountAssignment.WBSElementInternalID_2
    left outer join       Z_I_PPM_PurchaseOrderVerLatest as Version                   on Version.PurchaseOrder = ProjectPOItemLink.PurchaseOrder
    left outer join       Z_I_PPM_LatestPaymentCert      as LatestPaymentCert         on  LatestPaymentCert.PurchaseOrder     = ProjectPOItemLink.PurchaseOrder
                                                                                      and LatestPaymentCert.PurchaseOrderItem = ProjectPOItemLink.PurchaseOrderItem
                                                                                      and LatestPaymentCert.WBSElement        = ProjectPOItemLink.WBSElement
                                                                                      and LatestPaymentCert.Project           = ProjectPOItemLink.ProjectExternalID

    left outer join       Z_C_PPM_PAYMENTCERTGENINFO     as _PaymentCertGenInfo       on  _PaymentCertGenInfo.PurchaseOrder     = ProjectPOItemLink.PurchaseOrder
                                                                                      and _PaymentCertGenInfo.PurchaseOrderItem = ProjectPOItemLink.PurchaseOrderItem
                                                                                      and _PaymentCertGenInfo.WBSElement        = ProjectPOItemLink.WBSElement
                                                                                      and _PaymentCertGenInfo.Project           = ProjectPOItemLink.ProjectExternalID

    left outer join       Z_I_PPM_PurchaseDocumentItem   as PurchaseDocumentItem      on  ProjectPOItemLink.PurchaseOrder     = PurchaseDocumentItem.PurchaseOrder
                                                                                      and ProjectPOItemLink.PurchaseOrderItem = PurchaseDocumentItem.PurchaseOrderItem
    left outer join       Z_I_PPM_PurchaseDocumentHeader as PurchaseDocumentHeader    on ProjectPOItemLink.PurchaseOrder = PurchaseDocumentHeader.PurchaseOrder


    left outer join       Z_I_CndnTypeTaxClassification  as CndnTypeTaxClassification on  CndnTypeTaxClassification.TaxCode          = PurchaseDocumentItem.TaxCode
                                                                                      and CndnTypeTaxClassification.DepartureCountry = 'AE'

    left outer join       Z_I_ConditionsItem             as ConditionsItem            on ConditionsItem.ConditionRecord = CndnTypeTaxClassification.ConditionRecord

  association [1] to Z_C_PPM_UIExcludeCompanyCode    as _ExcludeCompanyCode on $projection.PO = _ExcludeCompanyCode.PurchaseOrder

  composition [1..*] of Z_I_PPM_SubContractorPayCert as _SubContractorPayCert
{
  key ProjectPOItemLink.PurchaseOrder                                                                                     as PO,
  key ProjectPOItemLink.PurchaseOrderItem                                                                                 as POItem,
  key ProjectPOItemLink.ProjectExternalID                                                                                 as Project,
  key ProjectPOItemLink.WBSElement                                                                                        as WBSElement,
      //  key cast ('4500001598' as ebeln )            as PO,
      //  key cast ('00010' as ebelp)     as POItem,
      //  key cast ('AATI-0000005' as abap.char(24)) as Project,
      //  key cast ('AATI-0000005' as abap.char(24)) as WBSElement,

      @Semantics.amount.currencyCode: 'DocumentCurrency'
      //POItem.GrossAmount                                                                          as POValue, -UAT Remove
      POValue.TotalContractAmount                                                                                         as POValue,
      POItem.PurchaseOrderItemText                                                                                        as Description,
      PO.PurchasingProcessingStatus                                                                                       as Status,
      POItem.DocumentCurrency,
      Supplier.Supplier,
      Supplier.SupplierName,
      ProjectPOItemLink.WBSDescription,
      Version.LatestVersion,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      cast ( (POItem.GrossAmount - LatestPaymentCert._PaymentCertificate.PCCdTotComp) as bbwert )                         as OpenAmount,

      --Optimization 2026-03-09
     
      LatestPaymentCert._PaymentCertificate.PCStatus                                                                      as LatestPCStatus,
      LatestPaymentCert._PaymentCertificate.PCNumber                                                                      as LatestPCNumber,
      
      
      division( cast ( PurchaseDocumentItem.RetentionPct  as abap.dec(5,2)), 100,2)                                       as RETPC,
      PurchaseDocumentHeader.RetentionInd                                                                                 as RETTP,

      //Tax Pct
      division( cast (division( cast ( ConditionsItem.ConditionAmount as abap.dec(11,5)), 10,5) as abap.dec(11,5)),100,5) as TAXPCT,
      
      --Optimization 2026-03-09


      _ExcludeCompanyCode,
      _SubContractorPayCert

}
//where Product.Product = '000000000800000000'
