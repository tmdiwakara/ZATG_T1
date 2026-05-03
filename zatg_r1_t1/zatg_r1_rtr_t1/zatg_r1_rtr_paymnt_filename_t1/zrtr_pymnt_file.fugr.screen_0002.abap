PROCESS BEFORE OUTPUT.
  MODULE detail_init.
*
PROCESS AFTER INPUT.
  MODULE detail_exit_command AT EXIT-COMMAND.
  MODULE detail_set_pfstatus.
  CHAIN.
    FIELD zrtr_pymnt_file-bank_key .
    FIELD zrtr_pymnt_file-file_seq_no .
    FIELD zrtr_pymnt_file-channel .
    FIELD zrtr_pymnt_file-type .
    FIELD zrtr_pymnt_file-text .
    FIELD zrtr_pymnt_file-created_by .
    FIELD zrtr_pymnt_file-created_at .
    FIELD zrtr_pymnt_file-last_changed_by .
    FIELD zrtr_pymnt_file-last_changed_at .
    MODULE set_update_flag ON CHAIN-REQUEST.
  ENDCHAIN.
  CHAIN.
    FIELD zrtr_pymnt_file-bank_key .
    FIELD zrtr_pymnt_file-file_seq_no .
    FIELD zrtr_pymnt_file-channel .
    MODULE detail_pai.
  ENDCHAIN.
