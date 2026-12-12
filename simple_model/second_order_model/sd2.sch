v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
P 4 1 -810 -730 {}
N -930 -750 -880 -750 {lab=vin}
N -780 -750 -740 -750 {lab=#net1}
N -780 -750 -780 -670 {lab=#net1}
N -820 -750 -780 -750 {lab=#net1}
N -780 -610 -780 -370 {lab=vdac}
N -580 -750 -580 -670 {lab=#net2}
N -680 -750 -580 -750 {lab=#net2}
N -580 -750 -560 -750 {lab=#net2}
N -480 -750 -460 -750 {lab=vn}
N -480 -750 -480 -540 {lab=vn}
N -500 -750 -480 -750 {lab=vn}
N -580 -580 -340 -580 {lab=#net3}
N -580 -610 -580 -580 {lab=#net3}
N -480 -540 -340 -540 {lab=vn}
N 10 -530 140 -530 {lab=#net3}
N -580 -580 -580 -530 {lab=#net3}
N -300 -750 -300 -590 {lab=v1}
N -400 -750 -300 -750 {lab=v1}
N 10 -470 120 -470 {lab=n_cmp}
N -300 -750 -190 -750 {lab=v1}
N -120 -750 -80 -750 {lab=#net4}
N -20 -750 10 -750 {lab=#net5}
N 10 -750 10 -670 {lab=#net5}
N -120 -750 -120 -680 {lab=#net4}
N -130 -750 -120 -750 {lab=#net4}
N 140 -750 140 -580 {lab=v2}
N 70 -750 80 -750 {lab=#net6}
N 80 -750 80 -540 {lab=#net6}
N 80 -540 100 -540 {lab=#net6}
N 10 -580 10 -530 {lab=#net3}
N -580 -530 10 -530 {lab=#net3}
N 10 -580 100 -580 {lab=#net3}
N 10 -610 10 -580 {lab=#net3}
N 10 -380 10 -370 {lab=vdac_sh}
N -90 -380 10 -380 {lab=vdac_sh}
N 10 -410 10 -380 {lab=vdac_sh}
N -130 -440 -130 -430 {lab=0}
N -90 -430 -90 -420 {lab=0}
N -130 -430 -90 -430 {lab=0}
N -220 -370 -130 -370 {lab=vdac}
N -120 -620 -120 -490 {lab=vdac}
N -220 -490 -120 -490 {lab=vdac}
N -220 -490 -220 -370 {lab=vdac}
N -780 -370 -220 -370 {lab=vdac}
C {switch_v_xyce.sym} -850 -750 3 0 {name=S1 model=sw_ideal state=OFF}
C {vsource.sym} -960 -750 1 0 {name=V1 value="SIN(0.75 0.3 1708.984375)" savecurrent=false}
C {gnd.sym} -990 -750 1 0 {name=l1 lab=0}
C {capa.sym} -710 -750 3 0 {name=CS
m=1
value=1p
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
value=2p
footprint=1206
device="ceramic capacitor"}
C {vcvs.sym} -300 -560 0 0 {name=E_OpAmp value=2000}
C {vsource.sym} -610 -530 1 0 {name=Vcm value=0.75 savecurrent=false}
C {gnd.sym} -640 -530 1 0 {name=l6 lab=0}
C {code_shown.sym} -780 -280 0 0 {name=s5 only_toplevel=false
value="
.model sw_ideal sw(vt=0.75 vh=0.05 ron=100 roff=100Meg)

Vphi1 phi1 0 PULSE(0 1.5 0n   2n 2n 480n 1000n)
Vphi2 phi2 0 PULSE(0 1.5 500n 2n 2n 480n 1000n)

.ic v(v1)=0.75 v(vn)=0.75 v(v2)=0.75 v(vdac_sh)=0.75

.control
  tran 10n 50u uic
  plot v(v1) v(v2) v(vin)
  plot v(vdac)
.endc
"

}
C {lab_pin.sym} -300 -660 0 0 {name=p6 sig_type=std_logic lab=v1}
C {lab_pin.sym} -900 -750 1 0 {name=p7 sig_type=std_logic lab=vin
}
C {lab_pin.sym} -480 -670 2 0 {name=p8 sig_type=std_logic lab=vn}
C {bsource.sym} 120 -440 0 0 {name=B_cmp 
VAR=V 
FUNC="'(V(v2) >= 0.75) ? 1.25 : 0.25'" 
m=1}
C {gnd.sym} 120 -410 0 0 {name=l7 lab=0}
C {vcvs.sym} -130 -400 2 0 {name=E_dac value=1}
C {switch_v_xyce.sym} 10 -440 0 0 {name=S_sh
model=sw_ideal
state=OFF}
C {capa.sym} 10 -340 0 0 {name=C_sh
m=1
value=10p
footprint=1206
device="ceramic capacitor"}
C {gnd.sym} -130 -440 2 0 {name=l8 lab=0}
C {lab_pin.sym} -30 -440 0 0 {name=p5 sig_type=std_logic lab=phi1}
C {gnd.sym} -30 -420 1 0 {name=l9 lab=0}
C {gnd.sym} 10 -310 0 0 {name=l10 lab=0}
C {lab_pin.sym} 10 -390 2 0 {name=p9 sig_type=std_logic lab=vdac_sh}
C {lab_pin.sym} 80 -470 3 0 {name=p10 sig_type=std_logic lab=n_cmp}
C {lab_pin.sym} -780 -570 0 0 {name=p11 sig_type=std_logic lab=vdac}
C {switch_v_xyce.sym} -160 -750 3 0 {name=S6 model=sw_ideal state=OFF}
C {switch_v_xyce.sym} -120 -650 0 0 {name=S7 model=sw_ideal state=OFF}
C {capa.sym} -50 -750 3 0 {name=CS2
m=1
value=1p
footprint=1206
device="ceramic capacitor"}
C {switch_v_xyce.sym} 10 -640 0 0 {name=S8 model=sw_ideal state=OFF}
C {switch_v_xyce.sym} 40 -750 1 0 {name=S9 model=sw_ideal state=OFF}
C {vcvs.sym} 140 -560 0 0 {name=E_OpAmp2 value=2000}
C {capa.sym} 110 -750 3 0 {name=CI2
m=1
value=2p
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
C {lab_pin.sym} 140 -660 2 0 {name=p16 sig_type=std_logic lab=v2}
