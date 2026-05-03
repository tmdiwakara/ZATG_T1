/*&---------------------------------------------------------------------*
*& Consumption View Z_C_MDA_HRMINIMASTER                               *
*&---------------------------------------------------------------------*
*& Title        :  ATG Employee data from Oracle HCMS to S4
*& Item Ref     :  RICEF MDG_MDA-IB-I0043
*& Date         :  18/06/2025
*& Author       :  Sharmaan Fakhir / TM6750
*& Description  :  HR MiniManster Intergration consumption view
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& 18/06/2025   Sharmaan F    DS4K902100  Initial Development          */

@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'HR MiniMaster integration'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #L,
    dataClass: #MASTER
}
define root view entity Z_C_MDA_HRMiniMaster  
provider contract transactional_query as projection on Z_R_MDA_HRMiniMaster
{
    key EmployeeNumber,
    JoiningDate,
    EndingDate,
    Status,
    CompanyCode,
    CostCenter,
    LastName,
    FirstName,
    LineManager,
    
    OracleCompanyCode,
    OracleCostCenter,
    OracleStatus
}
