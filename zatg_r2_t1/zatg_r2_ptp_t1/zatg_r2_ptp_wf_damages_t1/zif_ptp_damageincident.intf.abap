INTERFACE zif_ptp_damageincident
  PUBLIC .
  """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
  "Status
  CONSTANTS gc_incident_status_1 TYPE zde_inc_status VALUE 'OPEN' ##NO_TEXT.
  CONSTANTS gc_incident_status_2 TYPE zde_inc_status VALUE 'IN-PROGRESS' ##NO_TEXT.
  CONSTANTS gc_incident_status_3 TYPE zde_inc_status VALUE 'CLOSED' ##NO_TEXT.
  CONSTANTS gc_incident_status_4 TYPE zde_inc_status VALUE 'DRAFT' ##NO_TEXT.

  """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
  "Priority
  CONSTANTS gc_incident_priority_1 TYPE zde_inc_status VALUE 'High' ##NO_TEXT.
  CONSTANTS gc_incident_priority_2 TYPE zde_inc_status VALUE 'Medium' ##NO_TEXT.
  CONSTANTS gc_incident_priority_3 TYPE zde_inc_status VALUE 'Low' ##NO_TEXT.


ENDINTERFACE.
