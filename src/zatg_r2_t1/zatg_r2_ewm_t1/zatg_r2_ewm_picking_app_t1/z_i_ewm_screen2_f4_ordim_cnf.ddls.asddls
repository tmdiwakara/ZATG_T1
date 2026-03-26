@EndUserText.label: 'Transfer Orders Aggregated Data'
define abstract entity Z_I_EWM_SCREEN2_F4_ORDIM_CNF

{
  key WarehouseNumber      : abap.char(4);
  key WarehouseOrder       : abap.numc(10);

      lgnum                : abap.char(4);
      tanum                : abap.numc(12);
      flghuto              : /scwm/flghuto;
      procty               : /scwm/de_procty;
      trart                : /scwm/lvs_trart;
      act_type             : /scwm/de_actty;
      prces                : /scwm/de_prces;
      procs                : /scwm/de_procs;
      tostat               : /scwm/de_tostat;
      created_by           : syuname;
      created_at           : tzntstmps;
      prsrc                : /scwm/de_prsrc;
      reason               : /scwm/de_reason;
      guid_stock           : abap.raw(16);
      idx_stock            : abap.char(3);
      guid_stock0          : abap.raw(16);
      matid                : abap.raw(16);
      batchid              : abap.raw(16);
      cat                  : abap.char(2);
      stock_doccat         : /scwm/de_stock_doccat;
      stock_doccat_ind     : abap.char(3);
      stock_docno          : abap.char(35);
      stock_itmno          : /scwm/de_stock_itmno;
      doccat               : /scwm/de_doccat;
      stock_usage          : abap.char(1);
      owner                : abap.char(10);
      owner_role           : abap.char(2);
      entitled             : abap.char(10);
      entitled_role        : /scwm/de_entitled_role;
      meins                : meins;
      altme                : abap.unit(3);
      letyp                : /scwm/de_hutyp;
      hu_empty             : abap.char(8);
      stokey1              : abap.char(5);
      stokey2              : abap.char(5);
       @Semantics.quantity.unitOfMeasure: 'UNIT_W'
      WEIGHT               : /scwm/de_nweight;
      UNIT_W               : /scwm/de_wgt_uom;
       @Semantics.quantity.unitOfMeasure: 'UNIT_V'
      VOLUM                : /scwm/de_nvolume;
      UNIT_V               : /scwm/de_vol_uom;
      CAPA                 : /scwm/de_capause;
      place_inv_recomm     : abap.char(1);

      @EndUserText.label   : 'Place Count indicator - Text'
      place_inv_ind        : abap.char(4);

      place_inv            : /scwm/de_place_inv;
      lowchk_inv           : /scwm/de_lowchk_inv;
      vfdat                : /scwm/sled;
      wdatu                : abap.dec(15);
      inspid               : /scwm/de_inspid;
      idplate              : abap.char(20);
      vltyp                : /scwm/ltap_vltyp;
      vlber                : /scwm/ltap_vlber;
      vlpla                : abap.char(18);
      srsrc                : /scwm/de_srsrc;
      stu_num              : /scwm/de_stu_num;
      sloc_type            : /scwm/de_loc_type;
      sguid_hu             : /scwm/guid_hu;
      vlenr                : abap.char(20);
      vanzl                : abap.dec(6);

      @Semantics.quantity.unitOfMeasure: 'meins'
      vsolm                : /scwm/ltap_vsolm;

      @Semantics.quantity.unitOfMeasure: 'altme'
      vsola                : /scwm/ltap_vsola;

      @Semantics.quantity.unitOfMeasure: 'altme'
      kquan                : /scwm/de_kquan;

      nltyp                : /scwm/ltap_nltyp;
      nlber                : /scwm/ltap_nlber;
      nlpla                : abap.char(18);
      drsrc                : /scwm/de_drsrc;
      dtu_num              : /scwm/de_dtu_num;
      dloc_type            : /scwm/de_loc_type;
      dguid_hu             : /scwm/guid_hu;
      nlenr                : abap.char(20);
      destd                : /scwm/de_destd;
      homve                : /scwm/ltap_homve;
      posty                : abap.char(1);
      negat                : abap.char(1);
      kzsub                : /scwm/ltap_kzsub;

      @Semantics.quantity.unitOfMeasure: 'zeiei'
      solpo                : /scwm/ltap_solpo;

      zeiei                : /scwm/lvs_zeiei;
      pick_all             : abap.char(1);
      pick_all_ind         : abap.char(4);
      routeto              : abap.char(1);
      rdoccat              : /scwm/de_doccat;
      rdocid               : /scwm/de_docid;
      ritmid               : /scwm/de_itmid;
      pripnt               : abap.numc(4);
      rtext                : abap.char(1);
      qdoccat              : /scwm/de_doccat;
      qdocid               : /scwm/de_docid;
      qitmid               : /scwm/de_itmid;
      whcount              : abap.char(1);
      wave                 : abap.numc(10);
      wave_itm             : abap.numc(6);
      l2skr                : /scwm/de_l2skr;
      nplei                : abap.char(1);
      noitm                : abap.numc(4);
      str_repl             : abap.char(1);
      pick_comp_dt         : /scwm/de_tocompl_dt;
      wklid                : /scwm/de_wklid;
      tologno              : abap.char(16);
      REPID                : /scwm/table_log_repid;
      TCODE                : /scwm/table_log_tcode;
      aarea                : abap.char(4);
      areawho              : /scwm/de_whoaa;
      wcr                  : /scwm/de_wcr;
      pathseq              : /scwm/de_sort;
      queue                : /scwm/de_queue;
      hutypgrp             : /scwm/de_hutypgrp;
      wavecat              : /scwm/de_wavecat;
      route                : /scmb/de_route_id;
      dstgrp               : /scwm/de_dstgrp;

      @EndUserText.label   : 'Package size'
      packstgr             : abap.char(3);

      who                  : abap.numc(10);
      huid                 : /scwm/de_whohuid;
      shiphuid             : /scwm/de_whohuid;
      whoseq               : /scwm/de_whoseq;
      maktx                : maktx;
      vlpla_verif          : abap.char(255);
      nlpla_verif          : abap.char(255);
      vlenr_verif          : abap.char(255);
      nlenr_verif          : abap.char(255);
      matid_verif          : abap.char(255);
      nista_verif          : abap.char(255);
      ndifa_verif          : abap.char(255);
      kquan_verif          : abap.char(255);
      resta_verif          : abap.char(255);
      huident              : abap.char(20);
      huident_verif        : abap.char(255);
      pickhu               : abap.char(20);
      pickhu_verif         : abap.char(255);
      batch_verif          : abap.char(255);
      batch_req            : abap.char(1);
      batch                : abap.char(10);
      hupos                : abap.char(2);
      hupos_verif          : abap.char(2);
      started_at           : tzntstmps;
      processor            : abap.char(12);
      man_assign           : /scwm/de_manassign;
      huent                : abap.char(1);
      huent_not_allowed    : abap_boolean;
      kquan_chr            : abap.char(255);
      vsola_chr            : abap.char(255);
      nista_chr            : abap.char(255);

      @Semantics.quantity.unitOfMeasure: 'altme'
      nista                : abap.quan(31,2);

      @Semantics.quantity.unitOfMeasure: 'altme'
      ndifa                : abap.quan(31,2);

      difty                : abap.char(1);

      @Semantics.quantity.unitOfMeasure: 'altme'
      resta                : abap.quan(31,2);

      batchid_o            : abap.char(10);
      batch_o              : abap.char(18);
      vlpla_o              : abap.char(20);
      vlenr_o              : abap.char(18);
      srsrc_o              : /scwm/de_rsrc;
      stu_num_o            : /scwm/de_tu_num;
      nlpla_o              : abap.char(18);
      nlenr_o              : abap.char(20);
      drsrc_o              : /scwm/de_rsrc;
      dtu_num_o            : /scwm/de_tu_num;
      matnr                : matnr;
      sumphu               : abap.numc(3);
      sumahu               : abap.numc(3);
      hazmat_ind           : abap.char(4);
      text_ind             : abap.char(4);
      more                 : abap.char(4);
      bind                 : abap.char(1);
      repl                 : abap.char(1);
      seqno                : abap.numc(6);
      selno                : abap.numc(3);
      last_step            : abap.char(6);
      sn_call              : abap_boolean;
      return_fcode         : abap.char(6);
      parti                : abap.char(1);
      open_qty             : abap.char(255);
      d_chg                : abap.char(1);
      iprcode              : abap.char(4);
      qidplate             : /scwm/de_idplate;
      sn_type              : abap.char(1);
      p_brgew              : abap.char(255);
      p_gewei              : /scwm/de_wgt_uom;
      p_volum              : abap.char(255);
      p_voleh              : /scwm/de_vol_uom;
      p_laeng              : abap.char(255);
      p_breit              : abap.char(255);
      p_hoehe              : abap.char(255);
      p_meabm              : /scwm/dimeh;
      cwrel                : abap.char(1);
      cwrel_ind            : abap.char(4);

      @Semantics.quantity.unitOfMeasure: 'cwunit'
      cwquan               : abap.quan(31,2);

      cwunit               : abap.unit(3);
      bprop                : abap.char(1);
      dbind                : abap.char(1);
      rfhu                 : abap.char(255);
      rfbatch              : abap.char(255);
      aisle                : /scwm/de_aisle;
      stack                : /scwm/de_stack;
      lvl_v                : /scwm/de_level;
      aisle_verif          : abap.char(255);
      stack_verif          : abap.char(255);
      lvl_v_verif          : abap.char(255);
      sumahu_verif         : abap.char(255);
      conf_error           : abap.char(1);
      sumchu               : abap.char(4);
      sumchu_verif         : abap.char(255);
      samdest              : abap.char(3);
      change_uom           : abap_boolean;
      samsorce             : abap.numc(3);
      samsorce_chr         : abap.char(255);

      @Semantics.quantity.unitOfMeasure: 'altme'
      combqty              : abap.quan(31,2);

      combqty_chr          : abap.char(255);
      combqty_verif        : abap.char(255);
      more_comb            : abap.char(4);
      uncomb               : abap_boolean;
      combination_grp      : abap.char(4);
      text_scr             : abap.char(255);
      logpos_ext           : abap.char(11);
      dlogpos_ext_wt       : abap.char(35);
      dlogpos_ext_wt_verif : abap.char(255);
      psa                  : /scwm/de_psa;
      stk_seg_long         : abap.char(40);
      req_seg_long         : abap.char(40);
      kanban               : abap.char(10);

      _Screen2F4Details    : association to parent Z_I_EWM_SCREEN2_F4_WT_LIST on  $projection.WarehouseNumber = _Screen2F4Details.WarehouseNumber
                                                                              and $projection.WarehouseOrder  = _Screen2F4Details.WarehouseOrder;
}
