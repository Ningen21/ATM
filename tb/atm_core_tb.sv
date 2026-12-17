`timescale 1ns / 1ps

module atm_core_tb;
    localparam int NUM_VEC = 22;

    logic        clk = 1'b0;
    logic        rst, card_masuk, pin_submit, cancel, back, restart, done, masuk_uang;
    logic [1:0]  user_action;
    logic [15:0] user_pin_in, trans_amount;
    logic [15:0] balance_out;
    logic [3:0]  state_out;
    logic        motor_en, locked_out;

    // Format tiap baris: flags(8)_act(4)_pin(16)_amt(16)_expState(4)_expBal(16) = 64 bit
    logic [63:0] vecs [0:NUM_VEC-1];
    int pass_cnt = 0;
    int fail_cnt = 0;

    atm_core dut (
        .clk         (clk),
        .rst         (rst),
        .card_masuk  (card_masuk),
        .pin_submit  (pin_submit),
        .cancel      (cancel),
        .back        (back),
        .restart     (restart),
        .done        (done),
        .masuk_uang  (masuk_uang),
        .user_pin_in (user_pin_in),
        .user_action (user_action),
        .trans_amount(trans_amount),
        .balance_out (balance_out),
        .state_out   (state_out),
        .motor_en    (motor_en),
        .locked_out  (locked_out)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("tb/atm_core.vcd");
        $dumpvars(0, atm_core_tb);
        $readmemh("tb/vectors.hex", vecs);

        for (int i = 0; i < NUM_VEC; i++) begin
            logic [7:0]  flags;
            logic [3:0]  exp_state;
            logic [15:0] exp_bal;

            @(negedge clk);
            {flags, user_action, user_pin_in, trans_amount, exp_state, exp_bal} =
                {vecs[i][63:56], vecs[i][53:52], vecs[i][51:36], vecs[i][35:20], vecs[i][19:16], vecs[i][15:0]};
            {rst, card_masuk, pin_submit, cancel, back, restart, done, masuk_uang} = flags;

            @(posedge clk);
            #1;
            if (state_out === exp_state && balance_out === exp_bal) begin
                pass_cnt++;
                $display("PASS vec[%02d] state=%0d bal=%0d motor=%0b lock=%0b",
                         i, state_out, balance_out, motor_en, locked_out);
            end else begin
                fail_cnt++;
                $display("FAIL vec[%02d] got(state=%0d, bal=%0d) exp(state=%0d, bal=%0d)",
                         i, state_out, balance_out, exp_state, exp_bal);
            end
        end

        $display("SUMMARY: PASS=%0d FAIL=%0d", pass_cnt, fail_cnt);
        $finish;
    end
endmodule