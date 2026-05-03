/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_R_OTC_CASE_DEL_STATUS-----------------------------------------*
*CDS Description : root view for caseID delivery status---------------------*
*------------------------------------------------------------------------*
*Created/Changed by         | ----Date------| Change#/Transport--*
*Karthik M (TM6382)         |  20250826     | DS4K903901
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root View for Cased ID Delivery Status'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity Z_R_OTC_CASE_DEL_STATUS as select from Z_I_OTC_CASE_DEL_STATUS as CaseDel
 inner join     Z_I_RDPSLSDOCCOMPLETEPARTNER   as _vbpaZF   on   CaseDel.Deliveryno     =  _vbpaZF.SDDocument
                                                            and _vbpaZF.PartnerFunction =  'ZF'
 inner join     I_BusinessPartner  as _but000 on _vbpaZF.Supplier = _but000.BusinessPartner
                                                            and _but000.SearchTerm2 = 'ONFL'                                                          
 left outer join        I_SDDocumentMultiLevelProcFlow as _vbfa   on  _vbfa.SubsequentDocument        = CaseDel.Deliveryno
                                                                 and _vbfa.PrecedingDocumentCategory = 'C'
 left outer join       I_SalesDocument                as _vbak   on _vbfa.PrecedingDocument = _vbak.SalesDocument
 left outer join       I_SalesDocumentItem            as _vbkd   on  _vbfa.PrecedingDocument = _vbkd.SalesDocument
{
    key CaseDel.Deliveryno,
    CaseDel.EventCode,
    CaseDel.DeliveryHub,
    CaseDel.FailureReason,
    CaseDel.CaseID,
    _vbkd.PurchaseOrderByCustomer as EcomOrder,
    _vbak.SalesDocumentType as Brand,
   
     //"Fixed Vlaues Reading from Parameter table based on Ricefid
      CaseDel._param[1: PropName1 = 'FEEDBACK'].PropertyVal1 as FeedBackType,
      CaseDel._param[1: PropName1 = 'CATEGORY'].PropertyVal1 as Category,
      CaseDel._param[1: PropName1 = 'SUBCATEGORY'].PropertyVal1 as SubCateogry,
      CaseDel._param[1: PropName1 = 'ORIGIN'].PropertyVal1 as Origin,
      CaseDel._param[1: PropName1 = 'INTERACTION'].PropertyVal1 as InteractionType,
      CaseDel.EventDescription
      
}
