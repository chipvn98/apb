vlib work

vlog -cover bcesft ../tb/apb_if.sv \
     ../tb/apb_assertions.sv \
     ../tb/apb_coverage.sv \
     ../tb/apb_stimulus.sv \
     ../tb/tb_top.sv

vsim -coverage tb_top

run -all

# ✅ Lưu coverage database đúng cách cho QuestaSim 10.2c
coverage save -file vsim.ucdb

# ✅ Xuất báo cáo coverage chi tiết
coverage report -details -output cov_report.txt

quit
