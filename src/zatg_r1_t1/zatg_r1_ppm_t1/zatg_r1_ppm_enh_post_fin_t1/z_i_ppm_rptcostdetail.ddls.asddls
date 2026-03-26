@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS View for project cost detail data'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity Z_I_PPM_RPTCOSTDETAIL
  with parameters
    p_report     : zhcvrnum
  as select from Z_T_PPM_RPTPROJECTHIERACHY(p_report: $parameters.p_report)

{


  key project                                                                                                           as ProjectInternalID,
  key counter,

      case when hierarchylevel = 2 or hierarchylevel = -1 or hierarchylevel = -2 then wbsinternalid else '00000000' end as WBSLevel2,
      case when hierarchylevel = 3 then wbsinternalid else '00000000' end                                               as WBSLevel3,
      case when hierarchylevel = 4 then wbsinternalid else '00000000' end                                               as WBSLevel4,
      case when hierarchylevel = -1 then wbsinternalid else '00000000' end                                              as WBSLevel6,
      case when hierarchylevel = -2 then wbsinternalid else '00000000' end                                              as WBSLevel7,


      case when hierarchylevel = 2 then description else null end                                                       as WBSLevel2Descr,
      case when hierarchylevel = 3 then description else null end                                                       as WBSLevel3Descr,
      case when hierarchylevel = 4 or hierarchylevel = -1 or hierarchylevel = -2  then description else null end        as WBSLevel4Descr,
      projecttype                                                                                                       as ProjectType,
      //case when hierarchylevel = 6 then description else null end as WBSLevel6Descr,

      project,
      project                                                                                                           as ProjectExternalID,

      hierarchylevel                                                                                                    as HierarchyLevel,
      description,
      projectdescription,
      projectobjectnumber,
      wbselement,
      wbsinternalid,


      wbselementdescription,
      wbselementobjectnumber

}
where
      hierarchylevel <> 1
  and hierarchylevel <> 0
