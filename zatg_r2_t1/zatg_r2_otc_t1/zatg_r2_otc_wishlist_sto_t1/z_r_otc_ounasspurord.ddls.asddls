@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root view for OunassPO'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType.serviceQuality:#X
@ObjectModel.usageType.sizeCategory:#XL
@ObjectModel.usageType.dataClass:#MIXED
define root view entity z_r_otc_ounasspurord
  as select from zotcounassheader
  composition [0..*] of Z_I_OUNASSPurordITEM as _Item
{
      
      key zotcounassheader.reqno as Reqno,
      zotcounassheader.po_num as PoNum,
      zotcounassheader.from_loc as FromLoc,
      zotcounassheader.to_loc as ToLoc,
      zotcounassheader.inv_type as InvType,
      zotcounassheader.exp_dc_date as ExpDcDate,
      zotcounassheader.comments as Comments,
      zotcounassheader.tsf_type as TsfType,
      zotcounassheader.req_status as ReqStatus,
      zotcounassheader.tsf_status as TsfStatus,
      zotcounassheader.error_msg as ErrorMsg,
      zotcounassheader.created_by as CreatedBy,
      zotcounassheader.created_at as CreatedAt,
      zotcounassheader.last_changed_by as LastChangedBy,
      zotcounassheader.last_changed_at as LastChangedAt,

      _Item
}
