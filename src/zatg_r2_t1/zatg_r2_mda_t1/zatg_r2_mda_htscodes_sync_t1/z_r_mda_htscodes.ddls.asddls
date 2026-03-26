@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: '##GENERATED ZMDAHTSCODES'
@ObjectModel.semanticKey: ['HTSCode']
@ObjectModel.usageType:{dataClass: #MASTER,serviceQuality: #X,sizeCategory: #S}
define root view entity Z_R_MDA_HTSCODES
  as select from Z_I_TrdClassfctnNmbr_T2 as HTSCodes
    
{
  key TrdClassfctnNmbr                                                                  as HTSCode,
      _TrdClassfctnNmbrText[1:Language=$session.system_language and TrdClassfctnNmbr = $projection.htscode ].TrdClassfctnNmbrText as HTSDesc,
      TrdClassfctnNmbrSchmCntnt,
      CreationDateTime                                                                    as CreatedAt,
      LastChangeDateTime                                                                  as UpdatedAt

}
