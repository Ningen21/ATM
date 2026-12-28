// DESim adapter. KEY active low. Keep SW stable before pressing KEY.
module Top(input logic CLOCK_50, input logic [3:0] KEY,
 input logic [9:0] SW, output logic [9:0] LEDR,
 output logic [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5);
 logic [3:0] meta, sync, prev;
 logic [9:0] sw1, sw2;
 logic [15:0] saved, bal;
 logic [3:0] st;
 wire motor, locked;
 wire rst = !KEY[0];
 wire go = prev[1] && !sync[1];
 wire stop_req = prev[2] && !sync[2];
 wire [1:0] action = (go && st==2) ? sw2[9:8] : 2'b11;
 // Freeze the amount when the menu choice is accepted.
 always_ff @(posedge CLOCK_50) begin
   if(rst) begin
     meta<=15; sync<=15; prev<=15; saved<=0; sw1<=0; sw2<=0;
   end else begin
     meta<=KEY; sync<=meta; prev<=sync; sw1<=SW; sw2<=sw1;
     if(go && st==2) saved<={8'd0,sw2[7:0]};
   end
 end
 atm_core core(.clk(CLOCK_50),.rst(rst),.card_masuk(go && st==0),
  .pin_submit(go && st==1),.cancel(stop_req),.back(go),
  .restart(go),.done(go),.masuk_uang(go),
  .user_pin_in(sw2[0] ? 16'h1234 : 16'h1111),
  .user_action(action),.trans_amount(saved),.balance_out(bal),
  .state_out(st),.motor_en(motor),.locked_out(locked));
 assign LEDR={locked,motor,bal[7:0]};
 function automatic [6:0] seg(input [3:0] x);
  case(x)
   0:seg=7'h40;1:seg=7'h79;2:seg=7'h24;3:seg=7'h30;
   4:seg=7'h19;5:seg=7'h12;6:seg=7'h02;7:seg=7'h78;
   8:seg=7'h00;9:seg=7'h10;10:seg=7'h08;11:seg=7'h03;
   12:seg=7'h46;13:seg=7'h21;14:seg=7'h06;default:seg=7'h0e;
  endcase
 endfunction
 assign HEX5=seg(st);
 assign HEX4=7'h7f;
 assign HEX3=seg(bal[15:12]);
 assign HEX2=seg(bal[11:8]);
 assign HEX1=seg(bal[7:4]);
 assign HEX0=seg(bal[3:0]);
endmodule
