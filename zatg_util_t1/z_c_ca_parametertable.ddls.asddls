@EndUserText.label: 'Maintain Parameter Table'
@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
define view entity Z_C_CA_PARAMETERTABLE
  as projection on Z_I_CA_PARAMETERTABLE
{
  key RicefId,
  key ActionCode,
  key PropSeq,
      PropName1,
      PropertyVal1,
      PropertyDesc1,
      PropName2,
      PropertyVal2,
      PropertyDesc2,
      PropName3,
      PropertyVal3,
      PropertyDesc3,
      PropName4,
      PropertyVal4,
      PropertyDesc4,
      PropName5,
      PropertyVal5,
      PropertyDesc5,
      PropertyData,
      ParaComment,
      Owner,
      CreatedBy,
      CreatedAt,
      LastChangedBy,
      LastChangedAt,
      @Consumption.hidden: true
      SingletonID,
      _ParameterTableAll : redirected to parent Z_C_CA_PARAMETERTABLE_S

}
