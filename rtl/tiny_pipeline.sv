module tiny_pipeline#(
    parameter int WIDTH = 4
) (
    input  logic             clk,
    input  logic             nrst,
    input  logic             stall_s2,

    input  logic             in_valid,
    input  logic [WIDTH-1:0] a,
    input  logic [WIDTH-1:0] b,
    input  logic [WIDTH-1:0] c,

    output logic             out_valid,
    output logic [WIDTH-1:0] y
);

    // Pipeline data registers
    logic [WIDTH-1:0] reg_s1, reg_s2, reg_s3;
    logic [WIDTH - 1:0] reg_c1;

    // Pipeline valid registers
    logic v1, v2, v3;

    always_ff @(posedge clk or negedge nrst) begin
        if (!nrst) begin
            // Reset all registers
            reg_s1 <= '0;
            reg_s2 <= '0;
            reg_s3 <= '0;
            reg_c1 <= '0;
            v1 <= 1'b0;
            v2 <= 1'b0;
            v3 <= 1'b0;
        end
        else begin
            // Stage 1 & 2: Freeze when downstream is stalled
            if (!stall_s2) begin
                reg_s1 <= a + b;
                reg_c1 <= c;
                v1     <= in_valid;
                //stage 2
                reg_s2 <= reg_s1 ^ reg_c1;
                v2     <= v1;
            end
            // else: reg_s1, reg_s2, v1, v2 all hold (implicit)

            // Stage 3: ALWAYS computes (datapath active)
            reg_s3 <= reg_s2 + 1;

            // Stage 3 valid: Insert bubble if upstream stalled
            v3 <= stall_s2 ? 1'b0 : v2;
        end
    end

    // Output assignments
    assign y = reg_s3;
    assign out_valid = v3;

endmodule

/* note for tmr: v3 is 1 after time 85ns from the first cycle and that never gets reset
so even though we set out_valid to 0, the continuious assign overrides that when it sets
out_valid = v3 here, we need to find a way to insert a 0 in in_valid after or while reading the valid output



*/