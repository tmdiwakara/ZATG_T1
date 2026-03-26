CLASS lhc_wfuser DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR wfuser RESULT result.
    METHODS after_create FOR DETERMINE ON SAVE
      IMPORTING keys FOR wfuser~after_create.

ENDCLASS.

CLASS lhc_wfuser IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD after_create.

    "1) Read the newly created wfuser entities
    READ ENTITIES OF z_r_ptp_damagewfuser
      IN LOCAL MODE
      ENTITY wfuser
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(lt_users).

    IF lt_users IS INITIAL.
      RETURN.
    ENDIF.

    "2) Build a single CREATE payload for the delegate entity
    DATA lt_create TYPE TABLE FOR CREATE z_r_ptp_damagewfdelegateuser.

    lt_create = VALUE #(
      FOR <lf_user> IN lt_users INDEX INTO lv_idx
        ( "NOTE: Prefer passing a real foreign key to the parent (e.g., wfuser_uuid) instead of %key
          %key              = <lf_user>-%key           " <-- Replace with foreign key field if needed
          %cid              = |CID_{ lv_idx }|
          wftype            = <lf_user>-wftype
          wfurole           = <lf_user>-wfuserrole
          responsibleperson = <lf_user>-responsibleperson
        )
    ).

    "3) Single EML call (no loop)
    MODIFY ENTITIES OF z_r_ptp_damagewfdelegateuser
      ENTITY z_r_ptp_damagewfdelegateuser
      CREATE FIELDS ( wftype wfurole responsibleperson )
      WITH lt_create
      MAPPED   DATA(ls_mapped)
      FAILED   DATA(ls_failed)
      REPORTED DATA(lt_reported).

    "4) Optional: handle failures / messages
    IF ls_failed IS NOT INITIAL OR lt_reported IS NOT INITIAL.
      " You can raise messages or map to RAP messages here
      " e.g., /BOBF/CM_FRW => create corresponding messages or log
    ENDIF.

  ENDMETHOD.

ENDCLASS.
