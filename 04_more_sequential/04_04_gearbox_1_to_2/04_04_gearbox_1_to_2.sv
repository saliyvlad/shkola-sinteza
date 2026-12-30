//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module gearbox_1_to_2
# (
    parameter width = 0
)
(
    input                    clk,
    input                    rst,

    input                    up_vld,    // upstream
    input  [    width - 1:0] up_data,

    output                   down_vld,  // downstream
    output [2 * width - 1:0] down_data
);
    // Task:
    // Implement a module that transforms a stream of data
    // from 'width' to the 2*'width' data width.
    //
    // The module should be capable to accept new data at each
    // clock cycle and produce concatenated 'down_data'
    // at each second clock cycle.
    //
    // The module should work properly with reset 'rst'
    // and valid 'vld' signals

    logic [width - 1:0] acc;
    logic               filled;  // first word of the pair is stored

    assign down_vld  = up_vld & filled;
    assign down_data = { acc, up_data };

    always_ff @ (posedge clk)
        if (rst)
        begin
            acc    <= '0;
            filled <= '0;
        end
        else if (up_vld)
            if (filled)
                filled <= '0;
            else
            begin
                acc    <= up_data;
                filled <= '1;
            end

endmodule
