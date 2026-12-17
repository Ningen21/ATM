module atm_core #(
    parameter logic [15:0] VALID_PIN    = 16'h1234,
    parameter logic [15:0] INIT_BALANCE = 16'd1000
) (
    input  logic        clk,
    input  logic        rst,
    input  logic        card_masuk,
    input  logic        pin_submit,
    input  logic        cancel,
    input  logic        back,
    input  logic        restart,
    input  logic        done,
    input  logic        masuk_uang,
    input  logic [15:0] user_pin_in,
    input  logic [1:0]  user_action,   // 00: withdraw, 01: deposit, 10: check_bal
    input  logic [15:0] trans_amount,
    output logic [15:0] balance_out,
    output logic [3:0]  state_out,
    output logic        motor_en,
    output logic        locked_out
);
    typedef enum logic [3:0] {
        IDLE       = 4'd0,
        AUTH       = 4'd1,
        MENU       = 4'd2,
        WITHDRAW   = 4'd3,
        DEPOSIT    = 4'd4,
        CHECK_BAL  = 4'd5,
        FAILED     = 4'd6,
        DISPENSE   = 4'd7,
        UPDATE_BAL = 4'd8
    } state_t;

    state_t      state_q, state_d;
    logic [15:0] balance_q, balance_d;
    logic [1:0]  fail_cnt_q, fail_cnt_d;
    logic        pin_ok;
    logic        saldo_ok;

    assign pin_ok      = (user_pin_in == VALID_PIN);
    assign saldo_ok    = (balance_q >= trans_amount);
    assign balance_out = balance_q;
    assign state_out   = state_q;

    always_ff @(posedge clk) begin
        if (rst) begin
            state_q    <= IDLE;
            balance_q  <= INIT_BALANCE;
            fail_cnt_q <= 2'd0;
        end else begin
            state_q    <= state_d;
            balance_q  <= balance_d;
            fail_cnt_q <= fail_cnt_d;
        end
    end

    always_comb begin
        state_d    = state_q;
        balance_d  = balance_q;
        fail_cnt_d = fail_cnt_q;
        motor_en   = 1'b0;
        locked_out = 1'b0;

        unique case (state_q)
            IDLE: begin
                fail_cnt_d = 2'd0;
                if (card_masuk) begin
                    state_d = AUTH;
                end
            end

            AUTH: begin
                if (cancel) begin
                    fail_cnt_d = 2'd0;
                    state_d    = IDLE;
                end else if (pin_submit) begin
                    if (pin_ok) begin
                        fail_cnt_d = 2'd0;
                        state_d    = MENU;
                    end else if (fail_cnt_q == 2'd2) begin
                        fail_cnt_d = 2'd3;
                        state_d    = FAILED;
                    end else begin
                        fail_cnt_d = fail_cnt_q + 2'd1;
                        state_d    = AUTH;
                    end
                end
            end

            MENU: begin
                if (cancel) begin
                    state_d = IDLE;
                end else begin
                    case (user_action)
                        2'b00:   state_d = WITHDRAW;
                        2'b01:   state_d = DEPOSIT;
                        2'b10:   state_d = CHECK_BAL;
                        default: state_d = MENU;
                    endcase
                end
            end

            WITHDRAW: begin
                if (cancel) begin
                    state_d = MENU;
                end else if (saldo_ok) begin
                    balance_d = balance_q - trans_amount;
                    state_d   = DISPENSE;
                end else begin
                    state_d   = FAILED;
                end
            end

            DEPOSIT: begin
                if (cancel) begin
                    state_d = MENU;
                end else if (masuk_uang) begin
                    balance_d = balance_q + trans_amount;
                    state_d   = UPDATE_BAL;
                end
            end

            CHECK_BAL: begin
                if (back) begin
                    state_d = MENU;
                end
            end

            FAILED: begin
                if (fail_cnt_q == 2'd3) begin
                    locked_out = 1'b1;
                    if (done) begin
                        fail_cnt_d = 2'd0;
                        state_d    = IDLE;
                    end
                end else if (restart) begin
                    state_d = MENU;
                end
            end

            DISPENSE: begin
                motor_en = 1'b1;
                if (done) begin
                    state_d = IDLE;
                end
            end

            UPDATE_BAL: begin
                if (back) begin
                    state_d = MENU;
                end
            end

            default: begin
                state_d = IDLE;
            end
        endcase
    end
endmodule
