//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module conv_last_to_first
# (
    parameter width = 8
)
(
    input                clock,
    input                reset,

    input                up_valid,
    input                up_last,
    input  [width - 1:0] up_data,

    output               down_valid,
    output               down_first,
    output [width - 1:0] down_data
);
    // Task:
    // Implement a module that converts 'last' input status signal
    // to the 'first' output status signal.
    //
    // See README for full description of the task with timing diagram.

    // A word is the first of its packet if the previously accepted
    // word was the last of the previous packet (or nothing was
    // accepted yet).

    logic expect_first;

    assign down_valid = up_valid;
    assign down_data  = up_data;
    assign down_first = up_valid & expect_first;

    always_ff @ (posedge clock)
        if (reset)
            expect_first <= '1;
        else if (up_valid)
            expect_first <= up_last;

endmodule
