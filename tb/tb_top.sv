/*
Top file for the testbench
Contains only the infrastructure for the testbench
*/

`timescale 1ns/1ps

// Import the package containing PipelineTest class
import pipeline_test_sv_unit::*;

module tb_top;

    parameter int WIDTH = 4;

    // Clock generation
    logic clk;
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Interface instantiation
    pipeline_if #(.WIDTH(WIDTH)) pif(clk);

    // DUT instantiation
    tiny_pipeline #(.WIDTH(WIDTH)) dut (
        .clk(clk),
        .nrst(pif.nrst),
        .stall_s2(pif.stall_s2),
        .in_valid(pif.in_valid),
        .a(pif.a),
        .b(pif.b),
        .c(pif.c),
        .out_valid(pif.out_valid),
        .y(pif.y)
    );

    // Monitor outputs
    always @(posedge clk) begin
        if (pif.out_valid) begin
            $display("[%0t] OUTPUT: y=%0d (valid)", $time, pif.y);
        end
    end

    // Test execution
    initial begin
        PipelineTest test;
        test = new(pif);
        test.run();

        #100;
        $finish;
    end

endmodule