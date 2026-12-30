//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module sort_floats_using_fsm (
    input                          clk,
    input                          rst,

    input                          valid_in,
    input        [0:2][FLEN - 1:0] unsorted,

    output logic                   valid_out,
    output logic [0:2][FLEN - 1:0] sorted,
    output logic                   err,
    output                         busy,

    // f_less_or_equal interface
    output logic      [FLEN - 1:0] f_le_a,
    output logic      [FLEN - 1:0] f_le_b,
    input                          f_le_res,
    input                          f_le_err
);

    // Task:
    // Implement a module that accepts three Floating-Point numbers and outputs them in the increasing order using FSM.
    //
    // Requirements:
    // The solution must have latency equal to the three clock cycles.
    // The solution should use the inputs and outputs to the single "f_less_or_equal" module.
    // The solution should NOT create instances of any modules.
    //
    // Notes:
    // res0 must be less or equal to the res1
    // res1 must be less or equal to the res1
    //
    // The FLEN parameter is defined in the "import/preprocessed/cvw/config-shared.vh" file
    // and usually equal to the bit width of the double-precision floating-point number, FP64, 64 bits.

    // Sorting network (a,b) (b,c) (a,b) unrolled over three cycles,
    // each cycle driving the single combinational f_less_or_equal.

    logic [FLEN - 1:0] x0, x1, x2;
    logic              err_r;

    enum logic [2:0]
    {
        st_idle,
        st_cmp0,  // compare x0, x1
        st_cmp1,  // compare x1, x2
        st_cmp2   // compare x0, x1
    }
    state, next_state;

    assign busy = state != st_idle;

    always_comb
        case (state)
            st_cmp0, st_cmp2:
            begin
                f_le_a = x0;
                f_le_b = x1;
            end
            st_cmp1:
            begin
                f_le_a = x1;
                f_le_b = x2;
            end
            default:
            begin
                f_le_a = unsorted [0];
                f_le_b = unsorted [1];
            end
        endcase

    always_comb
    begin
        next_state = state;
        case (state)
            st_idle: if (valid_in) next_state = st_cmp0;
            st_cmp0:               next_state = st_cmp1;
            st_cmp1:               next_state = st_cmp2;
            st_cmp2:               next_state = st_idle;
        endcase
    end

    always_ff @ (posedge clk)
        if (rst)
            state <= st_idle;
        else
            state <= next_state;

    always_ff @ (posedge clk)
        if (state == st_idle && valid_in)
        begin
            { x0, x1, x2 } <= unsorted;
            err_r <= '0;
        end
        else
        begin
            err_r <= err_r | f_le_err;

            case (state)
                st_cmp0: if (~ f_le_res) { x0, x1 } <= { x1, x0 };
                st_cmp1: if (~ f_le_res) { x1, x2 } <= { x2, x1 };
                st_cmp2: if (~ f_le_res) { x0, x1 } <= { x1, x0 };
                default: ;
            endcase
        end

    always_ff @ (posedge clk)
        if (rst)
        begin
            valid_out <= '0;
            sorted    <= '0;
            err       <= '0;
        end
        else
        begin
            valid_out <= (state == st_cmp2);

            if (state == st_cmp2)
            begin
                // Take the result of the final swap directly
                sorted <= f_le_res ? { x0, x1, x2 } : { x1, x0, x2 };
                err    <= err_r | f_le_err;
            end
        end

endmodule
