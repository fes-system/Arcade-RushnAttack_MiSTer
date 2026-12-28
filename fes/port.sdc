# The four free-running divider bits start at zero. Time their actual rising
# and falling edges from the 48 MHz source, including all inter-clock paths.
# The first rising edges occur on source rising edges 1, 2, 4 and 8.
foreach {index name first half} {
    0 greenberet_clk24 1 2
    1 greenberet_clk12 3 4
    2 greenberet_clk6  7 8
    3 greenberet_clk3 15 16
} {
    set divider_reg [get_registers "${base}|emu|GameCore|clks|clkdiv\[$index\]"]
    set divider_source [get_pins -compatibility_mode -nocase "${base}|emu|GameCore|clks|clkdiv\[$index\]|clk"]
    if {[get_collection_size $divider_reg] != 1 || [get_collection_size $divider_source] != 1} {
        error "Green Beret divider $index register or source clock changed"
    }
    create_generated_clock -name $name -source $divider_source -edges [list $first [expr {$first + $half}] [expr {$first + 2 * $half}]] $divider_reg
}
