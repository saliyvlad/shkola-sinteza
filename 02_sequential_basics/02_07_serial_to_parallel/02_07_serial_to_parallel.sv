//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module serial_to_parallel
# (
    parameter width = 8
)
(
    input                      clk,
    input                      rst,

    input                      serial_valid,
    input                      serial_data,

    output logic               parallel_valid,
    output logic [width - 1:0] parallel_data
);
    // Task:
    // Implement a module that converts single-bit serial data to the multi-bit parallel value.
    //
    // The module should accept one-bit values with valid interface in a serial manner.
    // After accumulating 'width' bits and receiving last 'serial_valid' input,
    // the module should assert the 'parallel_valid' at the same clock cycle
    // and output 'parallel_data' value.
    //
    // Note:
    // Check the waveform diagram in the README for better understanding.

    logic [width - 2:0]         acc;  // bits 0 .. width-2 of the word in progress
    logic [$clog2(width) - 1:0] cnt;  // number of bits stored in acc

    // The last bit arrives combinationally on the same cycle parallel_valid
    assign parallel_valid = serial_valid & (cnt == width - 1);
    assign parallel_data  = { serial_data, acc };

    always_ff @ (posedge clk)
        if (rst)
            cnt <= '0;
        else if (serial_valid)
            if (cnt == width - 1)
                cnt <= '0;
            else
            begin
                acc [cnt] <= serial_data;
                cnt       <= cnt + 1;
            end

endmodule
