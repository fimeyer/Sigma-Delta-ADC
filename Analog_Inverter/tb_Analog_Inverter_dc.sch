v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
N 10 -420 40 -420 {lab=v_in}
N 280 -420 300 -420 {lab=v_out}
C {/foss/designs/Analog_Inverter/Analog_Inverter.sym} 130 -420 0 0 {name=x1}
C {vsource.sym} 40 -570 0 0 {name=Vdd1 value=1.5 savecurrent=false
}
C {vsource.sym} 130 -570 0 0 {name=Vss value=0 savecurrent=false}
C {vsource.sym} 230 -570 0 0 {name=Vin value=3 savecurrent=false}
C {lab_pin.sym} 230 -600 0 0 {name=p1 sig_type=std_logic lab=v_in}
C {gnd.sym} 230 -540 0 0 {name=l1 lab=GND}
C {gnd.sym} 130 -540 0 0 {name=l2 lab=GND}
C {gnd.sym} 40 -540 0 0 {name=l3 lab=GND}
C {lab_pin.sym} 130 -600 0 0 {name=p2 sig_type=std_logic lab=Vss}
C {lab_pin.sym} 40 -600 0 0 {name=p3 sig_type=std_logic lab=Vdd}
C {lab_pin.sym} 10 -420 0 0 {name=p4 sig_type=std_logic lab=v_in}
C {lab_pin.sym} 200 -380 0 0 {name=p5 sig_type=std_logic lab=Vss}
C {lab_pin.sym} 200 -460 0 0 {name=p6 sig_type=std_logic lab=Vdd}
C {lab_pin.sym} 300 -420 2 0 {name=p7 sig_type=std_logic lab=v_out}
C {devices/code_shown.sym} 510 -990 0 0 {name=NGSPICE1 only_toplevel=true 
value="
*Vin v_in 0 dc 0 pulse(0 1.5 0 1n 1n 4n 10n)
.include /foss/designs/Analog_Inverter/Layout/Analog_Inverter_Layout__Analog_Inverter/magic_CC/Analog_Inverter.pex.spice

.control
reset
dc vin 0 1.5 0.01
save all
let VP = 1.5
let vo_mid = VP/2
let dvout = deriv(v(v_out))
meas DC VSW find v(v_in) when v(v_out)=vo_mid
meas DC VIL find v(v_in) WHEN dvout=-1 CROSS=1
meas DC VIH find v(v_in) WHEN dvout=-1 CROSS=2
meas DC VOL find v(v_out) WHEN dvout=-1 CROSS=2
meas DC VOH find v(v_out) WHEN dvout=-1 CROSS=1
echo VTC measurements
print VSW
print VIL
print VIH
print VOH
print VOL
echo
*set filetype=binary
write tb_inv_dc.raw v(v_in) v(v_out) dvout VSW VIL VIH VOL VOH

set xfont=fixed
plot v(v_out)
plot v(v(dvout))
.endc
"}
C {devices/code_shown.sym} 520 -350 0 0 {name=MODEL1 only_toplevel=true
format="tcleval( @value )"
value=".lib cornerMOSlv.lib mos_tt
" }
