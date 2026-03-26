@AbapCatalog.viewEnhancementCategory: [ #NONE ]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PR Weeks in Sales'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType: { serviceQuality: #X, sizeCategory: #S, dataClass: #MIXED }

define view entity Z_I_RET_PR_WIS
  as select from I_MaterialDocumentItem_2 as MaterialDoc

    inner join   Z_I_CA_PARAMETER         as Parameter on  MaterialDoc.GoodsMovementType = Parameter.PropertyVal1
                                                       and Parameter.RicefID             = 'RTL_E0040'
                                                       and Parameter.ActionCode          = 'PR_APPR_WIS'
                                                       and Parameter.PropName1           = 'MOVEMENT_TYPE'

{
  key MaterialDoc.Material,
  key MaterialDoc.Plant,

      @EndUserText.label: 'Weeks in Sales (Since First Sale)'
      (dats_days_between( min(MaterialDoc.PostingDate) , $session.system_date ) / 7) as Wis
}
group by
  MaterialDoc.Material,
  MaterialDoc.Plant;
