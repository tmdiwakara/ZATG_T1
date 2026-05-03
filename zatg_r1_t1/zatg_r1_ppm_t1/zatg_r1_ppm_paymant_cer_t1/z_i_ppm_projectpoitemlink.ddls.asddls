/*-----------------------------------------------------------*
*CDS : CDS view for Linking Project with PO Item ------------*
*------------------------------------------------------------*
*CDS Name : Z_I_PPM_ProjectDefinitionVH ---------------------*
*CDS Description : CDS view for Linking Project with PO Item *
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Vidura Amarakoon (TM6532)  |  20250601  | DS4K901950--------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS view for Linking Project with PO Item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PPM_ProjectPOItemLink

  //get all projects
  as select from    Z_I_ProjectBasicData           as Project
  //get wbs of projects
    left outer join I_WBSElementData_2             as WBS               on Project.ProjectInternalID = WBS.ProjectInternalID
  //inner join      I_WBSElementData_2             as WBS                         on Project.ProjectInternalID = WBS.ProjectInternalID
  //get aufnrs assigned to Projects
    left outer join Z_I_ProjectNetworkBasicData    as ProjectNetwork    on ProjectNetwork.ProjectInternalID = Project.ProjectInternalID

  //   on Project.ProjectInternalID = WBS.ProjectInternalID
  //get PO Items assigned to WBS Element or assigned to Project Network
    inner join      I_PurOrdAccountAssignmentAPI01 as AccountAssignment on AccountAssignment.WBSElementInternalID_2 = WBS.WBSElementInternalID
                                                                        or (
                                                                           AccountAssignment.ProjectNetwork         = ProjectNetwork.ProjectNetwork
                                                                           and ProjectNetwork.ProjectInternalID     = Project.ProjectInternalID
                                                                           and ProjectNetwork.WBSElementInternalID  = WBS.WBSElementInternalID
                                                                         )
    inner join      I_PurchaseOrderAPI01           as PO                on PO.PurchaseOrder = AccountAssignment.PurchaseOrder
    inner join      Z_I_PPM_ORIGINALCONTRACT       as _FirstItem        on PO.PurchaseOrder = _FirstItem.PurchaseOrder
  //@t inner join      I_PurchaseOrderItemAPI01       as POItem            on PO.PurchaseOrder = POItem.PurchaseOrder
{
  PO.PurchaseOrder,
  min(_FirstItem.MinPurchaseOrderItem) as PurchaseOrderItem, //CR0131: Get the first PO Item only
  Project.ProjectExternalID,
  WBS.WBSElement                       as WBSElement,
  //PO.Supplier,
  Project.ProjectDescription,
  //  PO.PaymentTerms,

  WBS.WBSDescription
}
group by

  PO.PurchaseOrder,
  Project.ProjectExternalID,
  WBS.WBSElement,
  Project.ProjectDescription,
  WBS.WBSDescription
