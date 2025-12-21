/*
Interface of the tb,
connects the TB to the DUT
*/

interface pipeline_if #(parameter int WIDTH = 4) (
    input logic clk
);

// all DUT signals in one place
logic nrst;
logic stall_s2;
logic in_valid;
logic [WIDTH - 1:0] a,b,c;
logic out_valid;
logic [WIDTH-1:0] y;

endinterface