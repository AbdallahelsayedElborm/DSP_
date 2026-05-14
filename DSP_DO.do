vlib work
vlog  pipelines.v DSP_top.v
vsim -voptargs=+acc work.TB_DSP
add wave *
run -all 
#quit -sim