@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root view for Jimmy log'
@Metadata.ignorePropagatedAnnotations: true
define root view entity Z_R_MDA_JIMMY_LOG
  as select from Z_I_MDA_JIMMY_LOG
{
      //  key GUID,
  key FileName,
  key LineNumber,
  key Counter,
      Message,
      RecordDate,
      ErrorCode,
      MessageType,
      GenericMaterial,
      VariantMaterial,
      DepartmentID,
      ClassID,
      SubclassID,
      VPN,
      ColorGroup,
      SizeGroup,
      ColorID,
      SizeID,
      VendorFabric,
      VendorColor,
      ItemDescription,
      Barcode,
      ZsupplierSite,
      SeasonID,
      PhaseID,
      TicketTypeID
}
