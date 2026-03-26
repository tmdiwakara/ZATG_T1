PROCESS BEFORE OUTPUT.
  MODULE liste_initialisieren.
  LOOP AT extract WITH CONTROL
   tctrl_zrtr_pymnt_file CURSOR nextline.
    MODULE liste_show_liste.
  ENDLOOP.
*
PROCESS AFTER INPUT.
  MODULE liste_exit_command AT EXIT-COMMAND.
  MODULE liste_before_loop.
  LOOP AT extract.
    MODULE liste_init_workarea.
    CHAIN.
      FIELD zrtr_pymnt_file-bank_key .
      FIELD zrtr_pymnt_file-file_seq_no .
      FIELD zrtr_pymnt_file-channel .
      FIELD zrtr_pymnt_file-type .
      FIELD zrtr_pymnt_file-text .
      FIELD zrtr_pymnt_file-created_by .
      FIELD zrtr_pymnt_file-last_changed_by .
      MODULE set_update_flag ON CHAIN-REQUEST.
    ENDCHAIN.
    FIELD vim_marked MODULE liste_mark_checkbox.
    CHAIN.
      FIELD zrtr_pymnt_file-bank_key .
      FIELD zrtr_pymnt_file-file_seq_no .
      FIELD zrtr_pymnt_file-channel .
      MODULE liste_update_liste.
    ENDCHAIN.
  ENDLOOP.
  MODULE liste_after_loop.
