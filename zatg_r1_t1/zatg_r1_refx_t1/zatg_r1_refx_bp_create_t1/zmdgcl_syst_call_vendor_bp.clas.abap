class ZMDGCL_SYST_CALL_VENDOR_BP definition
  public
  final
  create public .

public section.

  interfaces IF_BADI_INTERFACE .
  interfaces IF_USMD_SSW_SYST_METHOD_CALLER .
protected section.
private section.
ENDCLASS.



CLASS ZMDGCL_SYST_CALL_VENDOR_BP IMPLEMENTATION.


  method IF_USMD_SSW_SYST_METHOD_CALLER~CALL_SYSTEM_METHOD.

    case iv_service_name.

       when 'ZSERV_ACKNOWLEDGE_ARB_VEN'.

*      call acknowldegement logic here


      ENDCASE.

  endmethod.
ENDCLASS.
