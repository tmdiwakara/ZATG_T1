@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS View for Project Cost Header Details'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PPM_ProjCostHeaderData
  as select from    Z_I_ProjectBasicData           as Project
    inner join      I_WBSElementData_2             as WBSElement               on Project.ProjectInternalID = WBSElement.ProjectInternalID
    left outer join I_SalesDocumentItem            as SalesDocumentItem        on SalesDocumentItem.WBSElementInternalID = WBSElement.WBSElementInternalID
    left outer join I_SalesDocument                as SalesDocument            on SalesDocument.SalesDocument = SalesDocumentItem.SalesDocument
    inner join      Z_I_PPM_SalesDocumentFirstItem as SalesDocumentFirstItem   on  SalesDocumentFirstItem.SalesDocument = SalesDocumentItem.SalesDocument
                                                                               and SalesDocumentFirstItem.FirstItem     = SalesDocumentItem.SalesDocumentItem

    left outer join Z_I_ObjectStatus               as ObjectStatus             on  ObjectStatus.StatusObject     =    Project.ProjectObject
                                                                               and ObjectStatus.StatusIsInactive =    ' '
                                                                               and ObjectStatus.StatusCode       like 'E%'
  //and ObjectStatus.StatusCode = 'E0001'
    left outer join I_UserStatusText               as StatusText               on  StatusText.UserStatus    = ObjectStatus.StatusCode
                                                                               and StatusText.Language      = $session.system_language
                                                                               and StatusText.StatusProfile = 'ZTGPPMPS'
    left outer join Z_I_ProjectResponsiblePerson   as ProjectResponsiblePerson on ProjectResponsiblePerson.ResponsiblePerson = WBSElement.ResponsiblePerson
  //and ProjectResponsiblePerson.SAPOfficeUserName
    left outer join Z_I_User                       as ProjectManager           on ProjectManager.UserID = ProjectResponsiblePerson.SAPOfficeUserName
    left outer join Z_I_PPM_TENDERVALUE            as TurnkeyTenderValue       on  TurnkeyTenderValue.ProjectInternalID = Project.ProjectInternalID
                                                                               and TurnkeyTenderValue.ProjectType       = 'AT'
    left outer join Z_I_PPM_TENDERVALUE            as JoineryTenderValue       on  JoineryTenderValue.ProjectInternalID = Project.ProjectInternalID
                                                                               and JoineryTenderValue.ProjectType       = 'AJ'
    left outer join I_SDDocumentMultiLevelProcFlow as _vbfa                    on  _vbfa.PrecedingDocument     = SalesDocument.SalesDocument
                                                                               and _vbfa.PrecedingDocumentItem = SalesDocumentItem.SalesDocumentItem
    left outer join Z_I_PPM_TotalTenderCost        as TotalTenderCost          on TotalTenderCost.ProjectInternalID = Project.ProjectInternalID
  association to I_User as ProjectQS on ProjectQS.UserID = $session.user

{

  Project.ProjectInternalID,
  Project.ProjectExternalID,
  Project.ProjectDescription,
  //  WBSElement.WBSElementInternalID,
  WBSElement.WBSElement,
  WBSElement.WBSElementObject,
  SalesDocumentItem.SalesDocument                                     as MainContractNo,
  SalesDocumentItem.SalesDocumentItemText                             as ContractName,
  SalesDocumentItem._SoldToParty.BPCustomerFullName                   as ClientName,
  StatusText.UserStatusName                                           as ProjectStatusDescr,
  StatusText.UserStatus                                               as ProjectStatus,
  Project.ProjectInternalID                                           as ProjectNumber,
  Project.ProjectDescription                                          as ProjectName,
  ProjectManager.UserID                                               as ProjectManager,
  ProjectQS.UserID                                                    as ProjectQS,
  ProjectManager.UserDescription                                      as ProjectManagerDescr,
  ProjectQS.UserDescription                                           as ProjectQSDescr,
  SalesDocumentItem.CustomerPurchaseOrderDate,
  //SalesDocument.RequestedDeliveryDate,
  SalesDocument.AgrmtValdtyEndDate                                    as RequestedDeliveryDate,
  @Semantics.amount.currencyCode: 'TransactionCurrency'
  SalesDocument.TotalNetAmount                                        as MainContractTenderValue,
  @Semantics.amount.currencyCode: 'TransactionCurrency'
  SalesDocument.TotalNetAmount                                        as MainContractCurrentSell,
  SalesDocument.TransactionCurrency,
  @Semantics.amount.currencyCode: 'TransactionCurrency'
  $projection.MainContractTenderValue-TotalTenderCost.TotalTenderCost as TenderMarginOnRevenue,
  cast(
    round(
        case
            when cast($projection.MainContractTenderValue as abap.dec(17,2)) = 0 then 0
            else case
                when  division(cast($projection.TenderMarginOnRevenue as abap.dec(17,2)) , cast($projection.MainContractTenderValue as abap.dec(17,2)),8 ) * 100 > 999.99 then  cast(999.99 as abap.dec(5,2))
                when  division(cast($projection.TenderMarginOnRevenue as abap.dec(17,2)) , cast($projection.MainContractTenderValue as abap.dec(17,2)),8 ) * 100 < -999.99 then cast(-999.99 as abap.dec(5,2))
                else  division(cast($projection.TenderMarginOnRevenue as abap.dec(17,2)) , cast($projection.MainContractTenderValue as abap.dec(17,2)),8 ) * 100
            end
        end,
        2
    ) as abap.dec(5,2)
  )                                                                   as TenderMarginCombined_F,
  @Semantics.amount.currencyCode: 'TransactionCurrency'
  TurnkeyTenderValue.TenderValue                                      as TurnkeyTenderValue,
  @Semantics.amount.currencyCode: 'TransactionCurrency'
  JoineryTenderValue.TenderValue                                      as JoineryTenderValue

}
where
      WBSElement.WBSElementHierarchyLevel  = 1
  //and SalesDocumentItem.SalesDocument     = '1040000284'
  and SalesDocumentItem.SalesDocumentType  = 'ZPC1'
  and SalesDocumentItem.SDDocumentCategory = 'G'
