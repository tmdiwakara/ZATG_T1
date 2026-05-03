@EndUserText.label: 'MDG Change Request Attachment Handling'
@AccessControl.authorizationCheck: #CHECK
define view entity Z_I_MDA_MDGCrAttach
  as select from ztmda_cr_attach
  association to parent Z_R_MDA_MDGCrAttach_S as _MdgChangeRequestAll on $projection.SingletonID = _MdgChangeRequestAll.SingletonID
{
  key model        as Model,
  key boundary_app as BoundaryApp,
  key dms_doctyp   as DmsDoctyp,
  key counter      as Counter,
      boundary_lbl as BoundaryLbl,
      mandatory    as Mandatory,
      naming_key   as NamingKey,
      entity       as Entity,
      prefix       as Prefix,
      1            as SingletonID,
      _MdgChangeRequestAll

}
