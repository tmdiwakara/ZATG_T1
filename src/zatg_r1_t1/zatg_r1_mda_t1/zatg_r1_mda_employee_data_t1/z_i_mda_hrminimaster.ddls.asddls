/*&---------------------------------------------------------------------*
*& Basic View Z_I_MDA_HRMINIMASTER                                      *
*&---------------------------------------------------------------------*
*& Title        :  ATG Employee data from Oracle HCMS to S4
*& Item Ref     :  RICEF MDG_MDA-IB-I0043
*& Date         :  18/06/2025
*& Author       :  Sharmaan Fakhir / TM6750
*& Description  :  HR MiniManster Intergration basic view
*&---------------------------------------------------------------------*
*& M O D I F I C A T I O N   L O G                                     *
*&---------------------------------------------------------------------*
*& Date         Programmer    Request #   Description                  *
*&---------------------------------------------------------------------*
*& 18/06/2025   Sharmaan F    DS4K902100  Initial Development          */

@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'HR Mini-Master'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #L,
    dataClass: #MASTER
}

/*+[hideWarning] { "IDS" : [ "CARDINALITY_CHECK" ]  } */
define view entity Z_I_MDA_HRMiniMaster
  as select from Z_I_HCMPersonnelAction

  association [0..1] to Z_I_HCMPersonnelAction        as _PersonnelAction          on  $projection.HCMPersonnelNumber = _PersonnelAction.HCMPersonnelNumber
                                                                                   and _PersonnelAction.EndDate       = '99991231'

  association [0..1] to Z_I_HCMPersonalData           as _PersonalData             on  $projection.HCMPersonnelNumber = _PersonalData.HCMPersonnelNumber
                                                                                   and _PersonalData.EndDate          = '99991231'

  association [0..1] to Z_I_HCMOrganizationAssignment as _OrganizationalAssignment on  $projection.HCMPersonnelNumber    = _OrganizationalAssignment.HCMPersonnelNumber
                                                                                   and _OrganizationalAssignment.EndDate = '99991231'

  association [0..1] to Z_I_MDA_EmployeeLineManager   as _LineManager              on  $projection.HCMPersonnelNumber = _LineManager.HCMPersonnelNumber
                                                                                   and _LineManager.EndDate           = '99991231'
                                                                                   
{
  key cast( HCMPersonnelNumber as abap.numc( 8 ) ) as HCMPersonnelNumber,
      _PersonnelAction,
      _PersonalData,
      _OrganizationalAssignment,
      _LineManager

}
where
  EndDate = '99991231'
