v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
N -70 -40 -50 -40 {lab=in_p}
N -70 -0 -50 0 {lab=in_n}
N -10 10 -10 30 {lab=v_ref}
N -10 -50 40 -50 {lab=out}
C {vcvs.sym} -10 -20 0 0 {name=E1 value=2000}
C {ipin.sym} -70 -40 0 0 {name=p1 lab=in_p}
C {ipin.sym} -70 0 0 0 {name=p2 lab=in_n}
C {opin.sym} 40 -50 0 0 {name=p3 lab=out
}
C {ipin.sym} -10 30 3 0 {name=p4 lab=v_ref}
