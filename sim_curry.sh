# Test NetworkLine -----------------------------

iverilog -o wave ./src/NetworkLine.v \
                 ./src/SmartRouter.v \
                 ./src/BypassMux.v \
                 ./src/Allocator.v \
                 ./src/Arbitor.v \
                 ./src/BufferWrArb.v \
                 ./src/NxtRtrComp.v \
                 ./src/SwAlloc.v \
                 ./src/SwTrav.v \
                 ./src/VcAllocNby.v \
                 ./src/VcMux.v \
                 ./src/SyncFifo.v \
                 ./test/NetworkLine_tb.sv
# vvp -n wave
# open -a Scansion wave.vcd