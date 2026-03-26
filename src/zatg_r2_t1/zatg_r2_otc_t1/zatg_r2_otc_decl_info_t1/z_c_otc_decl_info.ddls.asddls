/*-----------------------------------------------------------*
*CDS-View Change Tracking------------------------------------*
*------------------------------------------------------------*
*CDS Name : Z_C_OTC_DECL_INFO   -----------------------------*
*CDS Description : Declaration info from S4H to LMD ---------*
*------------------------------------------------------------*
*Created/Changed by | ----Date----|Change#/Transport---------*
*Sandaruwan Herath (TM6653)  |  20250716  | DS4K902360-------*
*Description : Initial Development --------------------------*
*------------------------------------------------------------*/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for Declaration Info'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #M,
    dataClass: #MIXED
}
define root view entity Z_C_OTC_DECL_INFO
  provider contract transactional_query
  as projection on Z_R_OTC_DECL_INFO
{
  key Delivery,
      SalesOrganization,
      carrier,
      AWBNumber,
      declarationNum,
      EcomOrderNum,
      InvopiceNo,
      Vesion,
      DeclarationDate,
      CreatedOn,
      DeclarationStatus,
      Remarks,
      JobStatus,
      CreatedAt
}
