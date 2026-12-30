//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module conv_first_to_last_no_ready
# (
    parameter width = 8
)
(
    input                clock,
    input                reset,

    input                up_valid,
    input                up_first,
    input  [width - 1:0] up_data,

    output               down_valid,
    output               down_last,
    output [width - 1:0] down_data
);
    // Task:
    // Implement a module that converts 'first' input status signal
    // to the 'last' output status signal.
    //
    // See README for full description of the task with timing diagram.

    // A word is the last of its packet when the next accepted word
    // starts a new packet (downstream is always ready, so the stream
    // is delayed by one word).

    logic               held;
    logic [width - 1:0] acc;

    assign down_valid = held & up_valid;
    assign down_data  = acc;
    assign down_last  = up_first;

    always_ff @ (posedge clock)
        if (reset)
            held <= '0;
        else if (up_valid)
        begin
            acc  <= up_data;
            held <= '1;
        end

endmodule
