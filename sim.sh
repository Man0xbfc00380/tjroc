# Test NetworkLine -----------------------------

iverilog -o wave ./src/BF16ALU.v \
                 ./src/CurryALU.v \
                 ./test/CurryALU_tb.sv
vvp -n wave
open -a Scansion wave.vcd

# Test SmartRouter -----------------------------

# iverilog -o wave ./src/SmartRouter.v \
#                  ./src/Allocator.v \
#                  ./src/Arbitor.v \
#                  ./src/BufferWrArb.v \
#                  ./src/NxtRtrComp.v \
#                  ./src/SwAlloc.v \
#                  ./src/SwTrav.v \
#                  ./src/VcAllocNby.v \
#                  ./src/VcMux.v \
#                  ./src/SyncFifo.v \
#                  ./test/SmartRouter_tb.sv
# vvp -n wave
# open -a Scansion wave.vcd

# Test AccALU -----------------------------

# iverilog -o wave ./src/AccALU.v \
#                  ./test/AccALU_tb.sv
# vvp -n wave
# open -a Scansion wave.vcd