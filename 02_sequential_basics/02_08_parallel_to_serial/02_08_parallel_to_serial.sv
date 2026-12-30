//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module parallel_to_serial
# (
    parameter width = 8
)
(
    input                      clk,
    input                      rst,

    input                      parallel_valid,
    input        [width - 1:0] parallel_data,

    output                     busy,
    output logic               serial_valid,
    output logic               serial_data
);
    // Task:
    // Implement a module that converts multi-bit parallel value to the single-bit serial data.
    //
    // The module should accept 'width' bit input parallel data when 'parallel_valid' input is asserted.
    // At the same clock cycle as 'parallel_valid' is asserted, the module should output
    // the least significant bit of the input data. In the following clock cycles the module
    // should output all the remaining bits of the parallel_data.
    // Together with providing correct 'serial_data' value, module should also assert the 'serial_valid' output.
    //
    // Note:
    // Check the waveform diagram in the README for better understanding.

    logic [width - 2:0]         acc;  // bits still to be sent after bit 0
    logic [$clog2(width) - 1:0] cnt;  // number of bits stored in acc

    assign busy         = cnt != 0;
    assign serial_valid = parallel_valid | cnt != 0;
    assign serial_data  = parallel_valid ? parallel_data [0] : acc [0];

    always_ff @ (posedge clk)
        if (rst)
            cnt <= '0;
        else if (parallel_valid)
        begin
            acc <= parallel_data [width - 1:1];
            cnt <= width - 1;
        end
        else if (cnt != 0)
        begin
            acc <= { 1'b0, acc [width - 2:1] };
            cnt <= cnt - 1;
        end

endmodule
