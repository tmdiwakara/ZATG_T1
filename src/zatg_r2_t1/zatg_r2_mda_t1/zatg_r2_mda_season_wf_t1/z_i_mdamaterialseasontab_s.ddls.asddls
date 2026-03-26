@EndUserText.label: 'Material Season Table Singleton'
@AccessControl.authorizationCheck: #NOT_REQUIRED
define root view entity Z_I_MdaMaterialSeasonTab_S
  as select from I_Language
    left outer join zmda_season_mat on 0 = 0
  composition [0..*] of Z_I_Mda_MaterialSeasonTab as _MaterialSeasonTab
{
  key 1 as SingletonID,
  _MaterialSeasonTab,
  max( zmda_season_mat.local_last_changed_at ) as LastChangedAtMax,
  cast( '' as sxco_transport) as TransportRequestID,
  cast( 'X' as abap_boolean preserving type) as HideTransport
  
}
where I_Language.Language = $session.system_language
