v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
P 4 1 -100 -40 {}
N -220 -60 -170 -60 {lab=vin}
N -70 -60 -30 -60 {lab=#net1}
N -70 -60 -70 20 {lab=#net1}
N -110 -60 -70 -60 {lab=#net1}
N -70 80 -70 180 {lab=vdac}
N 130 -60 130 20 {lab=#net2}
N 30 -60 130 -60 {lab=#net2}
N 130 -60 150 -60 {lab=#net2}
N 230 -60 250 -60 {lab=vn}
N 230 -60 230 150 {lab=vn}
N 210 -60 230 -60 {lab=vn}
N 130 110 370 110 {lab=#net3}
N 130 80 130 110 {lab=#net3}
N 230 150 370 150 {lab=vn}
N 130 160 410 160 {lab=#net3}
N 130 110 130 160 {lab=#net3}
N 410 -60 410 100 {lab=v1}
N 310 -60 410 -60 {lab=v1}
N 180 220 290 220 {lab=n_cmp}
N -60 220 -60 300 {lab=vdac_sh}
N -60 300 180 300 {lab=vdac_sh}
N 180 280 180 300 {lab=vdac_sh}
N -20 220 -10 220 {lab=0}
N -10 180 -10 220 {lab=0}
N 180 300 180 320 {lab=vdac_sh}
C {switch_v_xyce.sym} -140 -60 3 0 {name=S1 model=sw_ideal state=OFF}
C {vsource.sym} -250 -60 1 0 {name=V1 value="SIN(0.75 0.3 1708.984375)" savecurrent=false}
C {gnd.sym} -280 -60 1 0 {name=l1 lab=0}
C {capa.sym} 0 -60 3 0 {name=CS
m=1
value=1p
footprint=1206
device="ceramic capacitor"}
C {switch_v_xyce.sym} -70 50 0 0 {name=S2 model=sw_ideal state=OFF}
C {lab_pin.sym} -110 50 0 0 {name=p2 sig_type=std_logic lab=phi2}
C {gnd.sym} -110 70 1 0 {name=l3 lab=0}
C {lab_pin.sym} -140 -20 3 0 {name=p1 sig_type=std_logic lab=phi1}
C {gnd.sym} -120 -20 0 0 {name=l2 lab=0}
C {switch_v_xyce.sym} 130 50 0 0 {name=S3 model=sw_ideal state=OFF}
C {lab_pin.sym} 90 50 0 0 {name=p3 sig_type=std_logic lab=phi1}
C {gnd.sym} 90 70 1 0 {name=l4 lab=0}
C {switch_v_xyce.sym} 180 -60 3 0 {name=S4 model=sw_ideal state=OFF}
C {lab_pin.sym} 180 -20 3 0 {name=p4 sig_type=std_logic lab=phi2
}
C {gnd.sym} 200 -20 0 0 {name=l5 lab=0}
C {capa.sym} 280 -60 3 0 {name=CI
m=1
value=2p
footprint=1206
device="ceramic capacitor"}
C {vcvs.sym} 410 130 0 0 {name=E_OpAmp value=2000}
C {vsource.sym} 100 160 1 0 {name=Vcm value=0.75 savecurrent=false}
C {gnd.sym} 70 160 1 0 {name=l6 lab=0}
C {code_shown.sym} -430 350 0 0 {name=s5 only_toplevel=false
value="
.model sw_ideal sw(vt=0.75 vh=0.05 ron=100 roff=100Meg)

Vphi1 phi1 0 PULSE(0 1.5 0n   2n 2n 480n 1000n)
Vphi2 phi2 0 PULSE(0 1.5 500n 2n 2n 480n 1000n)

.ic v(v1)=0.75 v(vn)=0.75 v(vdac_sh)=0.75

.control
  tran 10n 600u uic
  plot v(v1) v(vin)
  plot v(vdac)
.endc
"
}
C {lab_pin.sym} 410 30 0 0 {name=p6 sig_type=std_logic lab=v1}
C {lab_pin.sym} -190 -60 1 0 {name=p7 sig_type=std_logic lab=vin
}
C {lab_pin.sym} 230 20 2 0 {name=p8 sig_type=std_logic lab=vn}
C {bsource.sym} 290 250 0 0 {name=B_cmp 
VAR=V 
FUNC="'(V(v1) >= 0.75) ? 1.25 : 0.25'" 
m=1}
C {gnd.sym} 290 280 0 0 {name=l7 lab=0}
C {vcvs.sym} -40 180 3 0 {name=E_dac value=1}
C {switch_v_xyce.sym} 180 250 0 0 {name=S_sh
model=sw_ideal
state=OFF}
C {capa.sym} 180 350 0 0 {name=C_sh
m=1
value=100f
footprint=1206
device="ceramic capacitor"}
C {gnd.sym} -10 180 3 0 {name=l8 lab=0}
C {lab_pin.sym} 140 250 0 0 {name=p5 sig_type=std_logic lab=phi1}
C {gnd.sym} 140 270 1 0 {name=l9 lab=0}
C {gnd.sym} 180 380 0 0 {name=l10 lab=0}
C {lab_pin.sym} 180 300 2 0 {name=p9 sig_type=std_logic lab=vdac_sh}
C {lab_pin.sym} 250 220 3 0 {name=p10 sig_type=std_logic lab=n_cmp}
C {lab_pin.sym} -70 120 0 0 {name=p11 sig_type=std_logic lab=vdac}
