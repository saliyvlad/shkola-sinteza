//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module double_tokens
(
    input        clk,
    input        rst,
    input        a,
    output       b,
    output logic overflow
);
    // Task:
    // Implement a serial module that doubles each incoming token '1' two times.
    // The module should handle doubling for at least 200 tokens '1' arriving in a row.
    //
    // In case module detects more than 200 sequential tokens '1', it should assert
    // an overflow error. The overflow error should be sticky. Once the error is on,
    // the only way to clear it is by using the "rst" reset signal.
    //
    // Note:
    // Check the waveform diagram in the README for better understanding.
    //
    // Example:
    // a -> 10010011000110100001100100
    // b -> 11011011110111111001111110

    logic [8:0] pending;  // output tokens still to be emitted
    logic [8:0] run;      // number of consecutive '1' tokens seen
    logic       err;

    assign b        = pending != 0;
    assign overflow = err;

    always_ff @ (posedge clk)
        if (rst)
        begin
            pending <= '0;
            run     <= '0;
            err     <= '0;
        end
        else
        begin
            if (a && run >= 200) err <= 1'b1;  // more than 200 in a row

            run <= a ? run + 1 : '0;

            case ({ a & ~ err, pending != 0 })
                2'b00: pending <= pending;
                2'b01: pending <= pending - 1;
                2'b10: pending <= pending + 2;
                2'b11: pending <= pending + 1;  // +2 - 1
                default: ;
            endcase
        end

endmodule
