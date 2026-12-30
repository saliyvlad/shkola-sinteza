//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module halve_tokens
(
    input  clk,
    input  rst,
    input  a,
    output b
);
    // Task:
    // Implement a serial module that reduces amount of incoming '1' tokens by half.
    //
    // Note:
    // Check the waveform diagram in the README for better understanding.
    //
    // Example:
    // a -> 110_011_101_000_1111
    // b -> 010_001_001_000_0101

    // Every second incoming '1' token is passed through,
    // the toggle state carries over between groups.

    logic toggle;

    assign b = a & toggle;

    always_ff @ (posedge clk)
        if (rst)
            toggle <= '0;
        else if (a)
            toggle <= ~ toggle;

endmodule
