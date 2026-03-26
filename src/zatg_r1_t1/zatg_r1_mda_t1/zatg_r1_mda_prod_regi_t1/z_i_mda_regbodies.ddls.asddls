/*-----------------------------------------------------------------------*
*                       CDS-View Change Tracking                         *
*------------------------------------------------------------------------*
*CDS Name : Z_I_MDA_REGBODIES      --------------------------------------*
*CDS Description :Registration Bodies Value Help     --------------------*
*------------------------------------------------------------------------*
*Created/Changed by                 | ----Date------| Change#/Transport--*
*Thushara Samaradiwakara (TM6389)   |  20250625     | DS4K901770       --*
*Description : Initial Development --------------------------------------*
*------------------------------------------------------------------------*/
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Registration Body'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel:{
    usageType:{
        serviceQuality: #B,
        sizeCategory: #S,
        dataClass: #MASTER
    }
}

define view entity Z_I_MDA_REGBODIES
  as select from Z_I_CA_PARAMETER
{
  key PropertyVal1       as Country,
  key max(PropertyVal2)  as RegistrationBody,
      max(PropertyDesc2) as Description
}
where
      RicefID      = 'MDA-E-E0012'
  and ActionCode   = 'GCC_COUNTRY'
  and PropertyVal2 is not initial
group by
  RicefID,
  ActionCode,
  PropSeq,
  PropertyVal1
union select from Z_I_CA_PARAMETER
{
  key PropertyVal1       as Country,
  key max(PropertyVal3)  as RegistrationBody,
      max(PropertyDesc3) as Description
}
where
      RicefID      = 'MDA-E-E0012'
  and ActionCode   = 'GCC_COUNTRY'
  and PropertyVal3 is not initial
group by
  RicefID,
  ActionCode,
  PropSeq,
  PropertyVal1
union select from Z_I_CA_PARAMETER
{
  key PropertyVal1       as Country,
  key max(PropertyVal4)  as RegistrationBody,
      max(PropertyDesc4) as Description
}
where
      RicefID      = 'MDA-E-E0012'
  and ActionCode   = 'GCC_COUNTRY'
  and PropertyVal4 is not initial
group by
  RicefID,
  ActionCode,
  PropSeq,
  PropertyVal1
union select from Z_I_CA_PARAMETER
{
  key PropertyVal1       as Country,
  key max(PropertyVal5)  as RegistrationBody,
      max(PropertyDesc5) as Description
}
where
      RicefID      = 'MDA-E-E0012'
  and ActionCode   = 'GCC_COUNTRY'
  and PropertyVal5 is not initial
group by
  RicefID,
  ActionCode,
  PropSeq,
  PropertyVal1
