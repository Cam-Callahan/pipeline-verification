/*
Test class:
Logic that generates stimulus and checks results
*/
`timescale 1ns/1ps

class PipelineTest;  // ✅ Fixed typo

    // Reference to interface
    virtual pipeline_if vif;

    // Test statistics
    int pass_count;
    int fail_count;

    // Queue for expected results
    logic [3:0] expected_queue[$];

    // Constructor - called when we do: test = new(pif)
    function new(virtual pipeline_if vif);
        this.vif = vif;           // Save interface reference
        this.pass_count = 0;      // Initialize counters
        this.fail_count = 0;
        $display("PipelineTest Object Created");
    endfunction

    //━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    // MAIN ENTRY POINT - Called from tb_top
    //━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    task run();
        $display("\n========================================");
        $display("Pipeline Testbench Starting");
        $display("========================================\n");

        // Start monitor in background
        fork
            monitor();
        join_none

        // Run test sequence
        reset();
        test_normal();
        test_stalls();
        test_input_bubbles();

        // Wait for all outputs
        wait_for_completion();

        // Report results
        report();
        $display("Tests complete!");
    endtask

    //━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    // HELPER TASKS - Called by run()
    //━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

    // Reset sequence
    task reset();
        $display("[%0t] Resetting...", $time);
        vif.nrst = 0;
        vif.stall_s2 = 0;
        vif.in_valid = 0;
        vif.a = 0;
        vif.b = 0;
        vif.c = 0;

        repeat(3) @(posedge vif.clk);  // Hold reset for 3 cycles
        vif.nrst = 1;
        @(posedge vif.clk);
        $display("[%0t] Reset Complete\n", $time);
    endtask

    // Test 1: Normal operation (no stalls)
    task test_normal();
        $display("[%0t] TEST 1: Normal Operation", $time);  // ✅ Fixed $
        $display("--------------------------------------");

        vif.stall_s2 = 0;

        repeat(5) begin
            @(posedge vif.clk);
            vif.in_valid = 1;
            send_transaction(
                $urandom_range(0, 7),   // ✅ Reduced to avoid overflow
                $urandom_range(0, 7),
                $urandom_range(0, 15)
            );
        end

        vif.in_valid = 0;
        repeat(5) @(posedge vif.clk);
        $display("");  // ✅ Blank line for readability
    endtask

    // Test 2: Stall behavior
    task test_stalls();
        $display("[%0t] TEST 2: Stall Behavior", $time);  // ✅ Fixed $
        $display("--------------------------------------");

        // Send data
        @(posedge vif.clk);
        vif.in_valid = 1;
        send_transaction(5, 3, 2);

        // Assert stall
        @(posedge vif.clk);
        vif.stall_s2 = 1;
        $display("[%0t]   Stall asserted", $time);

        // Hold stall for 3 cycles
        repeat(3) @(posedge vif.clk);

        // Release stall
        vif.stall_s2 = 0;
        $display("[%0t]   Stall released", $time);

        vif.in_valid = 0;
        repeat(5) @(posedge vif.clk);
        $display("");
    endtask

    // Test 3: Input bubbles (in_valid toggling)
    task test_input_bubbles();
        $display("[%0t] TEST 3: Input Bubbles", $time);
        $display("--------------------------------------");

        vif.stall_s2 = 0;

        repeat(8) begin
            @(posedge vif.clk);
            vif.in_valid = $urandom_range(0, 1);

            if (vif.in_valid) begin
                send_transaction(
                    $urandom_range(0, 7),   // ✅ Reduced to avoid overflow
                    $urandom_range(0, 7),
                    $urandom_range(0, 15)
                );
            end else begin
                // ✅ Removed extra @(posedge vif.clk)
                $display("[%0t]   Bubble (in_valid=0)", $time);
            end
        end

        vif.in_valid = 0;
        repeat(5) @(posedge vif.clk);
        $display("");
    endtask

    //━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    // TRANSACTION SENDING
    //━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    task send_transaction(logic [3:0] a, b, c);
        logic [3:0] s1, s2, expected_y;

        // Drive inputs (NO extra @posedge - caller already waited)
        vif.a = a;
        vif.b = b;
        vif.c = c;
        vif.in_valid = 1;  // Make sure it's set

        // Calculate expected result
        s1 = a + b;          // Stage 1
        s2 = s1 ^ c;         // Stage 2
        expected_y = s2 + 1; // Stage 3

        // Save expected result for checking later
        expected_queue.push_back(expected_y);

        $display("[%0t]   Sent: a=%0d b=%0d c=%0d -> expect y=%0d",
                 $time, a, b, c, expected_y);
    endtask

    //━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    // MONITOR - Runs in parallel, checks outputs
    //━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    task monitor();
        logic [3:0] expected;

        forever begin
            @(posedge vif.clk);

            if (vif.out_valid) begin
                // Check if we have expected values
                if (expected_queue.size() > 0) begin
                    // Get expected value
                    expected = expected_queue.pop_front();

                    // Check actual vs expected
                    if (vif.y == expected) begin
                        $display("[%0t] [PASS] y=%0d (expected %0d)",
                                 $time, vif.y, expected);
                        pass_count++;
                    end else begin
                        $display("[%0t] [FAIL] y=%0d (expected %0d)",
                                 $time, vif.y, expected);
                        fail_count++;
                    end
                end else begin
                    $display("[%0t] [WARNING] Unexpected output: y=%0d",
                             $time, vif.y);
                end
            end
        end
    endtask

    //━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    // WAIT FOR COMPLETION
    //━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    task wait_for_completion();
        $display("[%0t] Waiting for pipeline to drain...", $time);

        vif.in_valid = 0;

        // Wait until all expected results have been checked
        while (expected_queue.size() > 0) begin
            @(posedge vif.clk);
        end

        // Extra cycles to be safe
        repeat(5) @(posedge vif.clk);

        $display("[%0t] Pipeline drained\n", $time);
    endtask

    //━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    // REPORT FINAL RESULTS
    //━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    task report();
        $display("\n========================================");
        $display("Test Summary");
        $display("========================================");
        $display("Tests Passed: %0d", pass_count);
        $display("Tests Failed: %0d", fail_count);

        if (fail_count == 0) begin
            $display("\n✓ ALL TESTS PASSED");
        end else begin
            $display("\n✗ SOME TESTS FAILED");
        end

        $display("========================================\n");
    endtask

endclass