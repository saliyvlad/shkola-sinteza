//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module float_discriminant (
    input                     clk,
    input                     rst,

    input                     arg_vld,
    input        [FLEN - 1:0] a,
    input        [FLEN - 1:0] b,
    input        [FLEN - 1:0] c,

    output logic              res_vld,
    output logic [FLEN - 1:0] res,
    output logic              res_negative,
    output logic              err,

    output logic              busy
);

    // Task:
    // Implement a module that accepts three Floating-Point numbers and outputs their discriminant.
    // The resulting value res should be calculated as a discriminant of the quadratic polynomial.
    // That is, res = b^2 - 4ac == b*b - 4*a*c
    //
    // Note:
    // If any argument is not a valid number, that is NaN or Inf, the "err" flag should be set.
    //
    // The FLEN parameter is defined in the "import/preprocessed/cvw/config-shared.vh" file
    // and usually equal to the bit width of the double-precision floating-point number, FP64, 64 bits.

    // res = b * b - 4 * a * c == b*b - (a*c + a*c)

    //------------------------------------------------------------------------
    // Registers

    logic [FLEN - 1:0] a_r, b_r, c_r;
    logic [FLEN - 1:0] ac;      // a * c
    logic [FLEN - 1:0] four_ac; // 4 * (a * c)
    logic [FLEN - 1:0] bb;      // b * b

    localparam logic [FLEN - 1:0] FOUR = 64'h4010_0000_0000_0000; // 4.0

    logic got_ac, got_bb, got_4ac;

    //------------------------------------------------------------------------
    // States

    enum logic [2:0]
    {
        st_idle,
        st_wait,   // waiting for products/sum to come back
        st_done
    }
    state, next_state;

    //------------------------------------------------------------------------
    // Unit interface

    logic               mul_ac_vld, mul_bb_vld, add_vld, sub_vld;
    logic               issued_add, issued_sub;

    logic [FLEN - 1:0]  res_mul_ac, res_mul_bb, res_add, res_sub;
    logic               vld_mul_ac, vld_mul_bb, vld_add, vld_sub;
    logic               err_mul_ac, err_mul_bb, err_add, err_sub;
    logic               busy_mul_ac, busy_mul_bb, busy_add, busy_sub;

    logic start;  // pulse that accompanies *_vld when a unit is fed

    f_mult u_mul_ac
    (
        .clk ( clk ), .rst ( rst ),
        .a ( a_r ), .b ( c_r ), .up_valid ( mul_ac_vld ),
        .res ( res_mul_ac ), .down_valid ( vld_mul_ac ),
        .busy ( busy_mul_ac ), .error ( err_mul_ac )
    );

    f_mult u_mul_bb
    (
        .clk ( clk ), .rst ( rst ),
        .a ( b_r ), .b ( b_r ), .up_valid ( mul_bb_vld ),
        .res ( res_mul_bb ), .down_valid ( vld_mul_bb ),
        .busy ( busy_mul_bb ), .error ( err_mul_bb )
    );

    f_mult u_mul4
    (
        .clk ( clk ), .rst ( rst ),
        .a ( ac ), .b ( FOUR ), .up_valid ( add_vld ),
        .res ( res_add ), .down_valid ( vld_add ),
        .busy ( busy_add ), .error ( err_add )
    );

    f_sub u_sub
    (
        .clk ( clk ), .rst ( rst ),
        .a ( bb ), .b ( four_ac ), .up_valid ( sub_vld ),
        .res ( res_sub ), .down_valid ( vld_sub ),
        .busy ( busy_sub ), .error ( err_sub )
    );

    //------------------------------------------------------------------------
    // Chaining: launch each operation once its operands are registered

    assign mul_ac_vld = start;
    assign mul_bb_vld = start;
    assign add_vld    = got_ac  & ~ issued_add;
    assign sub_vld    = got_4ac & got_bb & ~ issued_sub;

    always_comb
    begin
        next_state = state;

        case (state)
            st_idle: if (arg_vld) next_state = st_wait;
            st_wait: if (vld_sub) next_state = st_done;
            st_done: next_state    = st_idle;
        endcase
    end

    always_ff @ (posedge clk)
        if (rst) state <= st_idle;
        else     state <= next_state;

    always_ff @ (posedge clk)
        start <= (state == st_idle) & arg_vld;

    always_ff @ (posedge clk)
        if (rst)
        begin
            issued_add <= '0;
            issued_sub <= '0;
        end
        else
        begin
            if (add_vld) issued_add <= '1;
            if (sub_vld) issued_sub <= '1;
        end

    always_ff @ (posedge clk)
        if (state == st_idle && arg_vld)
        begin
            a_r <= a;
            b_r <= b;
            c_r <= c;

            got_ac  <= '0;
            got_bb  <= '0;
            got_4ac <= '0;

            issued_add <= '0;
            issued_sub <= '0;
        end
        else
        begin
            if (vld_mul_ac) begin ac      <= res_mul_ac; got_ac  <= '1; end
            if (vld_mul_bb) begin bb      <= res_mul_bb; got_bb  <= '1; end
            if (vld_add)    begin four_ac <= res_add;    got_4ac <= '1; end
        end

    //------------------------------------------------------------------------
    // Output

    always_ff @ (posedge clk)
        if (rst)
            res_vld <= '0;
        else
            res_vld <= (state == st_wait) & vld_sub;

    always_ff @ (posedge clk)
        if ((state == st_wait) && vld_sub)
        begin
            res          <= res_sub;
            res_negative <= res_sub [FLEN - 1];
            err          <= err_sub | err_add | err_mul_ac | err_mul_bb;
        end

    assign busy = state != st_idle;

endmodule
