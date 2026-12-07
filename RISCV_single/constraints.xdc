# ============================================================
# VIVADO BITSTREAM FIX - 2026-08-15
# Nexys A7-100T (xc7a100tcsg324-1) Constraints
# ============================================================

# System Clock: 100 MHz at E3
set_property -dict { PACKAGE_PIN E3 IOSTANDARD LVCMOS33 } [get_ports { clk }]
create_clock -add -name sys_clk_pin \
    -period 10.000 \
    -waveform {0 5} \
    [get_ports { clk }]

# Active-High Reset: BTNC at N17
set_property -dict { PACKAGE_PIN N17 IOSTANDARD LVCMOS33 } [get_ports { rst }]

# CFGBVS and CONFIG_VOLTAGE for 3.3V bank voltage
set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]

# ============================================================
# END OF CONSTRAINTS
# ============================================================
