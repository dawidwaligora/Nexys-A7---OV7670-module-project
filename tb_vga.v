`timescale 1ns / 1ps

module tb_vga;

    reg CLK100MHz = 0;

    wire [3:0] VGA_R;
    wire [3:0] VGA_G;
    wire [3:0] VGA_B;

    wire VGA_HS;
    wire VGA_VS;

    // Device Under Test
    top uut (
        .CLK100MHz(CLK100MHz),
        .VGA_R(VGA_R),
        .VGA_G(VGA_G),
        .VGA_B(VGA_B),
        .VGA_HS(VGA_HS),
        .VGA_VS(VGA_VS)
    );

    // 100 MHz clock
    always #5 CLK100MHz = ~CLK100MHz;

    // Test variables
    integer errors = 0;
    integer hs_pulses = 0;
    integer vs_pulses = 0;
    integer blanking_checks = 0;

    time hs_fall_time;
    time vs_fall_time;

    time hs_period;
    time hs_width;

    time vs_width;

    // =================================================
    // 1. Horizontal synchronization period
    // =================================================

    always @(negedge VGA_HS) begin

        if (hs_pulses > 0) begin

            hs_period = $time - hs_fall_time;

            if (hs_period != 32000) begin
                $display("ERROR: HS period = %0t ns", hs_period);
                errors = errors + 1;
            end

        end

        hs_fall_time = $time;
        hs_pulses = hs_pulses + 1;

    end

    // =================================================
    // 2. Horizontal synchronization pulse width
    // =================================================

    always @(posedge VGA_HS) begin

        if (hs_pulses > 0) begin

            hs_width = $time - hs_fall_time;

            if (hs_width != 3840) begin
                $display("ERROR: HS width = %0t ns", hs_width);
                errors = errors + 1;
            end

        end

    end

    // =================================================
    // 3. Vertical synchronization pulse width
    // =================================================

    always @(negedge VGA_VS) begin

        vs_fall_time = $time;
        vs_pulses = vs_pulses + 1;

    end

    always @(posedge VGA_VS) begin

        if (vs_pulses > 0) begin

            vs_width = $time - vs_fall_time;

            if (vs_width != 64000) begin
                $display("ERROR: VS width = %0t ns", vs_width);
                errors = errors + 1;
            end

        end

    end

    // =================================================
    // 4. RGB output and blanking test
    // =================================================

    always @(negedge CLK100MHz) begin

        // Check for unknown values on RGB outputs

        if ((^VGA_R) === 1'bx ||
            (^VGA_G) === 1'bx ||
            (^VGA_B) === 1'bx) begin

            $display("ERROR: Unknown RGB value at %0t ns", $time);
            errors = errors + 1;

        end

        // Check that RGB is black outside active video

        if (uut.video_on === 1'b0) begin

            blanking_checks = blanking_checks + 1;

            if (VGA_R !== 4'h0 ||
                VGA_G !== 4'h0 ||
                VGA_B !== 4'h0) begin

                $display("ERROR: RGB not black during blanking at %0t ns",
                         $time);

                errors = errors + 1;

            end

        end

    end

    // =================================================
    // 5. Main test
    // =================================================

    initial begin

        $display("------------------------------------");
        $display("       VGA AUTOMATIC TEST");
        $display("------------------------------------");

        // Wait for one complete VGA frame
        #17000000;

        $display("");
        $display("--------- TEST RESULTS -------------");

        // Check horizontal synchronization

        if (hs_pulses >= 525) begin
            $display("PASS: Horizontal synchronization");
        end
        else begin
            $display("FAIL: Too few HS pulses: %0d", hs_pulses);
            errors = errors + 1;
        end

        // Check vertical synchronization

        if (vs_pulses >= 1) begin
            $display("PASS: Vertical synchronization");
        end
        else begin
            $display("FAIL: No VS pulse detected");
            errors = errors + 1;
        end

        // Check blanking

        if (blanking_checks > 0) begin
            $display("PASS: RGB blanking checks: %0d",
                     blanking_checks);
        end
        else begin
            $display("FAIL: No blanking checks performed");
            errors = errors + 1;
        end

        // Final result

        $display("");

        if (errors == 0) begin
            $display("====================================");
            $display("          ALL TESTS PASSED");
            $display("====================================");
        end
        else begin
            $display("====================================");
            $display("       TEST FAILED: %0d errors", errors);
            $display("====================================");
        end

        $finish;

    end

endmodule