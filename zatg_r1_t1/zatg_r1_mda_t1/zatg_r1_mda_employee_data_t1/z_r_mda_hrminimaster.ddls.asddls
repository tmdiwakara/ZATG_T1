/*&---------------------------------------------------------------------*
*& Root View Z_R_MDA_HRMINIMASTER                                       *
*&---------------------------------------------------------------------*
*& Title        :  ATG Employee data from Oracle HCMS to S4
*& Item Ref     :  RICEF MDG_MDA-IB-I0043
*& Date         :  18/06/2025
*& Author       :  Sharmaan Fakhir / TM6750
*& Description  :  HR MiniManster Intergration root view entity
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& 18/06/2025   Sharmaan F    DS4K902100  Initial Development          */

@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'HR MiniMaster Integration'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #L,
    dataClass: #MASTER
}

define root view entity Z_R_MDA_HRMiniMaster
  as select from Z_I_MDA_HRMiniMaster
                                                        
{
  key HCMPersonnelNumber                                             as EmployeeNumber,
      _PersonnelAction.StartDate                                     as JoiningDate,
      _PersonnelAction.EndDate                                       as EndingDate,
      _PersonnelAction.HCMEmploymentStatus                           as Status,
      _OrganizationalAssignment.CompanyCode,
      _OrganizationalAssignment.CostCenter,
      _PersonalData.HCMEmployeeLastName                              as LastName,
      _PersonalData.HCMEmployeeFirstName                             as FirstName,
      cast( _LineManager.HCMManagerPersonnelNumber as abap.numc(8) ) as LineManager,
      
      //Oracle Mapping fields - required for POST operation only
      cast( '' as abap.char(5)  ) as OracleCompanyCode,
      cast( '' as abap.char(15) ) as OracleCostCenter,
      cast( '' as abap.char(10) ) as OracleStatus
}
