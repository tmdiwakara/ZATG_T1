CLASS zcl_ptp_incidentindetail DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_amdp_marker_hdb.
    CLASS-METHODS: getincidentindetail FOR TABLE FUNCTION z_i_ptp_incidentindetails.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_ptp_incidentindetail IMPLEMENTATION.
  METHOD getincidentindetail BY DATABASE FUNCTION FOR HDB
  LANGUAGE SQLSCRIPT
  OPTIONS READ-ONLY USING zptp_wf_dmg_hist .
    RETURN select client, incident_id as IncidentID, createdby from zptp_wf_dmg_hist
    orDER BY createdat desc
    limit 5;

  ENDMETHOD.

ENDCLASS.
