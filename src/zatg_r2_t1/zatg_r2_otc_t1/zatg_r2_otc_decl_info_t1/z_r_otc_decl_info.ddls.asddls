/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_R_OTC_DECL_INFO   -----------------------------*
*CDS Description : Declaration info from S4H to LMD ---------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Sandaruwan Herath (TM6653)  |  20250716  | DS4K902360-------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Declaration Information'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_R_OTC_DECL_INFO
  as select distinct from    Z_I_DEC_INF_VER              as maxVer
    inner join      Z_I_DECLARE_INF              as decInfo   on  maxVer.Delivery = decInfo.Delivery
                                                              and maxVer.Version  = decInfo.DecVersion
    inner join      I_DeliveryDocument           as delDoc    on decInfo.Delivery = delDoc.DeliveryDocument
    left outer join Z_I_RDPSLSDOCCOMPLETEPARTNER as partner   on delDoc.DeliveryDocument   = partner.SDDocument
                                                              and(
                                                                partner.PartnerFunction    = 'ZF'
                                                                or partner.PartnerFunction = 'ZR'
                                                              )
    left outer join Z_I_DEC_STATUS               as decStatus on decInfo.DecStatus = decStatus.DecStatus
    left outer join    Z_I_OTC_LATESTDOCUMENTFLOW     as _LatestFlow on _LatestFlow.SubsequentDocument = delDoc.DeliveryDocument
    left outer join I_SDDocumentMultiLevelProcFlow as _vbfa       on  _vbfa.SubsequentDocument         = delDoc.DeliveryDocument
                                                                        and _vbfa.SubsequentDocumentCategory = _LatestFlow.SubsequentDocumentCategory
                                                                        and _vbfa.ProcessFlowLevel           = _LatestFlow.ProcessFlowLevel
    left outer join       I_SalesDocument                as _vbkd       on _vbfa.PrecedingDocument = _vbkd.SalesDocument                                                                   
{
  key delDoc.DeliveryDocument  as Delivery,
      delDoc.SalesOrganization as SalesOrganization,
      partner.Supplier         as carrier,
      delDoc.ZZ1_AWB_DLH       as AWBNumber,
      delDoc.ZZ1_DEC_DLH       as declarationNum,
      _vbkd.PurchaseOrderByCustomer  as EcomOrderNum,
      decInfo.InvoiceNo        as InvopiceNo,
      decInfo.DecVersion       as Vesion,
      decInfo.DecDatest        as DeclarationDate,
      decInfo.createdon        as CreatedOn,
      decStatus.DecName        as DeclarationStatus,
      ''                       as Remarks,
      decInfo.JobScheduled     as JobStatus,
      decInfo.createdat        as CreatedAt
      
}
