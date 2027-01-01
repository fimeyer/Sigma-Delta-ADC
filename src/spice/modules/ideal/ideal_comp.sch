v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
N -30 -40 70 -40 {lab=#net1}
N -30 40 -30 60 {lab=#net2}
N -30 120 -30 140 {lab=0}
N -110 40 -30 40 {lab=#net2}
N -30 20 -30 40 {lab=#net2}
N -150 -30 -150 -10 {lab=0}
N -110 -10 -110 10 {lab=0}
N -150 -10 -110 -10 {lab=0}
N -180 50 -150 50 {lab=out}
N -110 10 -70 10 {lab=0}
N -70 -50 -70 -10 {lab=phi}
N 70 20 70 40 {lab=0}
C {bsource.sym} 70 -10 0 0 {name=B1 VAR=V 
FUNC="'(V(v_in) >= V(v_ref)) ? \{vref_high\} : \{vref_low\}'" 
m=1}
C {capa.sym} -30 90 0 0 {name=C1
m=1
value=\{c_comp\}
footprint=1206
device="ceramic capacitor"}
C {vcvs.sym} -150 20 2 0 {name=E1 value=1}
C {gnd.sym} -30 140 0 0 {name=l1 lab=0}
C {gnd.sym} -150 -30 2 0 {name=l2 lab=0}
C {opin.sym} -180 50 2 0 {name=p1 lab=out}
C {ipin.sym} -70 -50 0 0 {name=p2 lab=phi}
C {gnd.sym} 70 40 0 0 {name=l3 lab=0}
C {ipin.sym} 70 -80 0 0 {name=p3 lab=v_ref}
C {ipin.sym} 70 -110 0 0 {name=p4 lab=v_in}
C {switch_ngspice.sym} -30 -10 0 0 {name=S1 
model= sw_ideal}
