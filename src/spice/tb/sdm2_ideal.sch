v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
P 4 1 -810 -730 {}
N -930 -750 -880 -750 {lab=x}
N -780 -750 -740 -750 {lab=#net1}
N -780 -750 -780 -670 {lab=#net1}
N -820 -750 -780 -750 {lab=#net1}
N -580 -750 -580 -670 {lab=#net2}
N -680 -750 -580 -750 {lab=#net2}
N -580 -750 -560 -750 {lab=#net2}
N -480 -750 -460 -750 {lab=vn}
N -500 -750 -480 -750 {lab=vn}
N -580 -570 -580 -530 {lab=#net3}
N -300 -750 -300 -560 {lab=y1}
N -400 -750 -300 -750 {lab=y1}
N -300 -750 -190 -750 {lab=y1}
N -120 -750 -80 -750 {lab=#net4}
N -20 -750 10 -750 {lab=#net5}
N 10 -750 10 -670 {lab=#net5}
N -120 -750 -120 -680 {lab=#net4}
N -130 -750 -120 -750 {lab=#net4}
N 70 -750 80 -750 {lab=#net6}
N -580 -530 10 -530 {lab=#net3}
N 10 -570 10 -530 {lab=#net3}
N 110 -530 160 -530 {lab=#net3}
N -120 -620 -120 -450 {lab=v}
N -580 -570 -420 -570 {lab=#net3}
N -580 -610 -580 -570 {lab=#net3}
N -480 -550 -420 -550 {lab=vn}
N -480 -750 -480 -550 {lab=vn}
N 10 -570 100 -570 {lab=#net3}
N 10 -610 10 -570 {lab=#net3}
N 80 -550 100 -550 {lab=#net6}
N 80 -750 80 -550 {lab=#net6}
N 140 -750 220 -750 {lab=y2}
N 220 -750 220 -450 {lab=y2}
N 110 -530 110 -470 {lab=#net3}
N 10 -530 110 -530 {lab=#net3}
N 110 -450 220 -450 {lab=y2}
N -120 -450 -40 -450 {lab=v}
N -780 -450 -120 -450 {lab=v}
N -780 -610 -780 -450 {lab=v}
C {switch_v_xyce.sym} -850 -750 3 0 {name=S1 model=sw_ideal state=OFF}
C {vsource.sym} -960 -750 1 0 {name=V1 value="SIN(\{vcm\} \{a\} \{f\})" savecurrent=false}
C {gnd.sym} -990 -750 1 0 {name=l1 lab=0}
C {capa.sym} -710 -750 3 0 {name=CS
m=1
value=\{cs1\}
footprint=1206
device="ceramic capacitor"}
C {switch_v_xyce.sym} -780 -640 0 0 {name=S2 model=sw_ideal state=OFF}
C {lab_pin.sym} -820 -640 0 0 {name=p2 sig_type=std_logic lab=phi2}
C {gnd.sym} -820 -620 1 0 {name=l3 lab=0}
C {lab_pin.sym} -850 -710 3 0 {name=p1 sig_type=std_logic lab=phi1}
C {gnd.sym} -830 -710 0 0 {name=l2 lab=0}
C {switch_v_xyce.sym} -580 -640 0 0 {name=S3 model=sw_ideal state=OFF}
C {lab_pin.sym} -620 -640 0 0 {name=p3 sig_type=std_logic lab=phi1}
C {gnd.sym} -620 -620 1 0 {name=l4 lab=0}
C {switch_v_xyce.sym} -530 -750 3 0 {name=S4 model=sw_ideal state=OFF}
C {lab_pin.sym} -530 -710 3 0 {name=p4 sig_type=std_logic lab=phi2
}
C {gnd.sym} -510 -710 0 0 {name=l5 lab=0}
C {capa.sym} -430 -750 3 0 {name=CI
m=1
value=\{ci1\}
footprint=1206
device="ceramic capacitor"}
C {vsource.sym} -610 -530 1 0 {name=Vcm value=\{vcm\} savecurrent=false}
C {gnd.sym} -640 -530 1 0 {name=l6 lab=0}
C {code_shown.sym} -780 -280 0 0 {name=s5 only_toplevel=false
value="
.include ../../common/params.inc
.include ../../common/ideal_switch.inc
.include ../../common/ideal_comp.inc
.include ../../common/ideal_clk.inc

.model sw_ideal sw(vt=\{vcm\} vh=\{vh_sw\} ron=\{ron_sw\} roff=\{roff_sw\})

Vphi1 phi1 0 PULSE(0 \{vdd\} \{phi1_delay\}   \{t_rise\} \{t_fall\} \{t_high\} \{t_clk\})
Vphi2 phi2 0 PULSE(0 \{vdd\} \{phi2_delay\} \{t_rise\} \{t_fall\} \{t_high\} \{t_clk\})


.control
  save v(x) v(y1) v(y2) v(v)
  tran $&tstep $&tstop 0 $&tmax
  let lin-tstart = lin_tstart
  let lin-tstop  = lin_tstop
  let lin-tstep  = lin_tstep
  linearize v(x) v(y1) v(y2) v(v)

  set wr_singlescale          ; Zeit nur einmal als erste Spalte
  echo time x y1 y2 v > ../../../../results/spice_sdm2_ideal.csv
  set appendwrite
  wrdata ../../../../results/spice_sdm2_ideal.csv v(x) v(y1) v(y2) v(v)
  quit
.endc
"

}
C {lab_pin.sym} -300 -660 0 0 {name=p6 sig_type=std_logic lab=y1}
C {lab_pin.sym} -900 -750 1 0 {name=p7 sig_type=std_logic lab=x
}
C {lab_pin.sym} -480 -670 2 0 {name=p8 sig_type=std_logic lab=vn}
C {lab_pin.sym} -780 -570 0 0 {name=p11 sig_type=std_logic lab=v}
C {switch_v_xyce.sym} -160 -750 3 0 {name=S6 model=sw_ideal state=OFF}
C {switch_v_xyce.sym} -120 -650 0 0 {name=S7 model=sw_ideal state=OFF}
C {capa.sym} -50 -750 3 0 {name=CS2
m=1
value=\{cs2\}
footprint=1206
device="ceramic capacitor"}
C {switch_v_xyce.sym} 10 -640 0 0 {name=S8 model=sw_ideal state=OFF}
C {switch_v_xyce.sym} 40 -750 1 0 {name=S9 model=sw_ideal state=OFF}
C {capa.sym} 110 -750 3 0 {name=CI2
m=1
value=\{ci2\}
footprint=1206
device="ceramic capacitor"}
C {lab_pin.sym} -30 -640 1 0 {name=p12 sig_type=std_logic lab=phi1
}
C {lab_pin.sym} -160 -710 0 0 {name=p13 sig_type=std_logic lab=phi1

}
C {lab_pin.sym} -160 -650 0 0 {name=p14 sig_type=std_logic lab=phi2}
C {lab_pin.sym} 40 -790 1 0 {name=p15 sig_type=std_logic lab=phi2}
C {gnd.sym} 20 -790 2 0 {name=l11 lab=0}
C {gnd.sym} -140 -710 0 0 {name=l12 lab=0}
C {gnd.sym} -160 -630 1 0 {name=l13 lab=0}
C {gnd.sym} -30 -620 1 0 {name=l14 lab=0}
C {lab_pin.sym} 220 -670 2 0 {name=p16 sig_type=std_logic lab=y2
2}
C {/foss/designs/Sigma-Delta-ADC/src/spice/modules/ideal/ideal_comp.sym} 40 -450 2 0 {name=x1}
C {lab_pin.sym} 110 -430 2 0 {name=p19 sig_type=std_logic lab=phi1}
C {/foss/designs/Sigma-Delta-ADC/src/spice/modules/ideal/ideal_opamp.sym} -360 -560 0 0 {name=x2}
C {/foss/designs/Sigma-Delta-ADC/src/spice/modules/ideal/ideal_opamp.sym} 160 -560 0 0 {name=x3}
