module fpga_wrapper (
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
    input  logic [1:0]  user_action,
    input  logic [15:0] trans_amount,
    output logic [6:0]  seg_out,
    output logic [3:0]  state_monitor,
    output logic        motor_en,
    output logic        locked_out
);
    logic [15:0] balance_bus;

    atm_core u_core (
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
        .balance_out (balance_bus),
        .state_out   (state_monitor),
        .motor_en    (motor_en),
        .locked_out  (locked_out)
    );

    // Dekoder 7-segment aktif-rendah menampilkan kode state (0-8)
    always_comb begin
        case (state_monitor)
            4'd0:    seg_out = 7'b1000000;
            4'd1:    seg_out = 7'b1111001;
            4'd2:    seg_out = 7'b0100100;
            4'd3:    seg_out = 7'b0110000;
            4'd4:    seg_out = 7'b0011001;
            4'd5:    seg_out = 7'b0010010;
            4'd6:    seg_out = 7'b0000010;
            4'd7:    seg_out = 7'b1111000;
            4'd8:    seg_out = 7'b0000000;
            default: seg_out = 7'b1111111;
        endcase
    end
endmodule