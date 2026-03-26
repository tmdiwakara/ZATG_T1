/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_I_OTC_RET_PICKDETAILS   -----------------------*
*CDS Description : Ret pick data     ------------------------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Sandaruwan Herath (TM6653)  |  20251003  | DS4K902348-------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Retuen delivery related pick details'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_OTC_RET_PICKDETAILS
  as select distinct from    I_DeliveryDocument             as DelDoc
    left outer join I_SDDocumentMultiLevelProcFlow as _vbfa_j on  _vbfa_j.SubsequentDocument        = DelDoc.DeliveryDocument
                                                              and _vbfa_j.PrecedingDocumentCategory = 'J'
    left outer join I_SDDocumentMultiLevelProcFlow as _vbfa_h on  _vbfa_h.SubsequentDocument        = DelDoc.DeliveryDocument
                                                              and _vbfa_h.PrecedingDocumentCategory = 'H'
    left outer join I_SalesDocument                as _vbak_h on _vbfa_h.PrecedingDocument = _vbak_h.SalesDocument
    left outer join Z_I_OTC_RTN_AWB_UTL            as _rtnawb on _rtnawb.Delivery = _vbfa_j.PrecedingDocument
{
  DelDoc.DeliveryDocument     as DeliveryDocument,
  DelDoc.DeliveryDocumentType as DeliveryDocumentType,
  case 
       when _vbak_h.ZZ1_PickupFlag_SDH is null or _vbak_h.ZZ1_PickupFlag_SDH = '' then 'N'
       else 'Y'
        end                    as PickUpTask,
  case
       when _vbak_h.ZZ1_SPL_INSTRUCT_SDH is null or _vbak_h.ZZ1_SPL_INSTRUCT_SDH = '' then 'N'
       else 'Y'
       end                    as CBJNo
//  case _rtnawb.Utilize
//       when 'X' then 'N'
//       else 'Y'
//       end                    as PickUpTask,
//  case
//       when _rtnawb.Utilize = 'X' then 'N'
//       when _vbak_h.ZZ1_SPL_INSTRUCT_SDH is null or _vbak_h.ZZ1_SPL_INSTRUCT_SDH = '' then 'N'
//       else 'Y'
//       end                    as CBJNo
}
