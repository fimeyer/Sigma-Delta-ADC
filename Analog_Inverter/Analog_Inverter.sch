v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
N 140 -170 140 -130 {lab=Vout}
N 140 -170 260 -170 {lab=Vout}
N 140 -210 140 -170 {lab=Vout}
N 70 -240 70 -100 {lab=Vin}
N 70 -240 100 -240 {lab=Vin}
N 70 -100 100 -100 {lab=Vin}
N 140 -70 140 -20 {lab=Vss}
N 140 -100 240 -100 {lab=Vss}
N 240 -100 240 -20 {lab=Vss}
N 140 -20 240 -20 {lab=Vss}
N 40 -20 140 -20 {lab=Vss}
N 140 -310 140 -270 {lab=Vdd}
N 140 -240 220 -240 {lab=Vdd}
N 220 -310 220 -240 {lab=Vdd}
N 140 -310 220 -310 {lab=Vdd}
N 30 -310 140 -310 {lab=Vdd}
C {sg13_lv_nmos.sym} 120 -100 0 0 {name=M1
l=0.52u
w=0.40u
ng=1
m=1
model=sg13_lv_nmos
spiceprefix=X
}
C {sg13g2_pr/sg13_lv_pmos.sym} 120 -240 0 0 {name=MP1
l=0.52u
w=0.40u
ng=1
m=1
model=sg13_lv_pmos
spiceprefix=X
}
C {ipin.sym} 70 -170 0 0 {name=p1 lab=Vin}
C {opin.sym} 260 -170 0 0 {name=p3 lab=Vout}
C {iopin.sym} 30 -310 2 0 {name=p2 lab=Vdd}
C {iopin.sym} 40 -20 2 0 {name=p4 lab=Vss}
