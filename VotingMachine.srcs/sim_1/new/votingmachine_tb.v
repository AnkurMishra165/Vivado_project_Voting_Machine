`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 07/17/2025 01:00:34 PM
// Design Name: 
// Module Name: votingmachine_tb
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


`timescale 1ns/1ps

module votingmachine_tb;

  // DUT I/Os
  reg clock;
  reg reset;
  reg mode;
  reg button1, button2, button3, button4;
  wire [7:0] led;

  // Instantiate the DUT
  votingmachine uut (
    .clock(clock),
    .reset(reset),
    .mode(mode),
    .button1(button1),
    .button2(button2),
    .button3(button3),
    .button4(button4),
    .led(led)
  );

  // Clock generation: 10ns period = 100MHz
  always #5 clock = ~clock;

  // Simulate a button press (held for sufficient cycles)
  task press_button(input integer candidate);
    begin
      case(candidate)
        1: button1 = 1;
        2: button2 = 1;
        3: button3 = 1;
        4: button4 = 1;
      endcase

      // Hold the button for ~11 cycles (required to generate valid_vote)
      repeat(12) @(posedge clock);

      // Release all buttons
      button1 = 0;
      button2 = 0;
      button3 = 0;
      button4 = 0;

      // Wait after vote
      repeat(5) @(posedge clock);
    end
  endtask

  initial begin
    // Initial states
    clock = 0;
    reset = 1;
    mode = 0; // Start in voting mode
    button1 = 0;
    button2 = 0;
    button3 = 0;
    button4 = 0;

    // Apply reset
    #20;
    @(posedge clock);
    reset = 0;

    // Vote: Candidate 1
    press_button(1);

    // Vote: Candidate 2
    press_button(2);

    // Vote: Candidate 1 again
    press_button(1);

    // Vote: Candidate 4
    press_button(4);

    // Wait before switching to result mode
    repeat(10) @(posedge clock);

    // View result (Mode = 1)
    mode = 1;
    @(posedge clock);

    // Press button to display votes of candidate 1
    press_button(1);  // Should show 2 votes

    // Press button to display votes of candidate 2
    press_button(2);  // Should show 1 vote

    // Press button to display votes of candidate 3
    press_button(3);  // Should show 0 vote

    // Press button to display votes of candidate 4
    press_button(4);  // Should show 1 vote

    // End simulation
    #100;
    $finish;
  end

  initial begin
    $dumpfile("votingmachine_tb.vcd");
    $dumpvars(0, votingmachine_tb);
  end

endmodule

