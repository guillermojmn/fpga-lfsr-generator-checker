# Constraints: gen_chk.xdc
# Target board: ZCU216 RFSoC (xczu49dr-ffvf1760-2-e)
# IOSTANDARD: LVCMOS18 (1.8V I/O bank)
#
# Loopback wiring:
#   sw=0 -> pin_out_1 active -> connect G13 to J13 with a cable
#   sw=1 -> pin_out_2 active -> connect J14 to J13 with a cable

# Output pins (demux outputs)
set_property PACKAGE_PIN G13       [get_ports pin_out_1]   ;# Channel 1 output
set_property PACKAGE_PIN J14       [get_ports pin_out_2]   ;# Channel 2 output
set_property IOSTANDARD  LVCMOS18  [get_ports pin_out_1]
set_property IOSTANDARD  LVCMOS18  [get_ports pin_out_2]

# Input pin (loopback return)
set_property PACKAGE_PIN J13       [get_ports pin_in]
set_property IOSTANDARD  LVCMOS18  [get_ports pin_in]

# Suppress warnings for unconstrained I/O (expected in loopback test)
set_property SEVERITY {Warning} [get_drc_checks NSTD-1]
set_property SEVERITY {Warning} [get_drc_checks UCIO-1]
