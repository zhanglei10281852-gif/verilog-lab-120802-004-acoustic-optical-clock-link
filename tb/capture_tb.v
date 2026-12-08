`timescale 1ns / 1ps
module capture_tb;
    reg [0:0] reset_core;
    reg [0:0] reset_gate;
    reg [0:0] reset_audio;
    reg [0:0] ref_gate;
    reg [0:0] ref_audio;
    reg [7:0] gate_ref_id;
    reg [7:0] audio_ref_id;
    reg [15:0] gate_count;
    reg [15:0] audio_count;
    reg [0:0] gate_event;
    reg [0:0] gate_edge;
    reg [7:0] event_id;
    reg [0:0] sample_valid;
    reg [13:0] pcm;
    reg [0:0] take;
    reg [0:0] row_reset_core;
    reg [0:0] row_reset_gate;
    reg [0:0] row_reset_audio;
    reg [0:0] row_ref_gate;
    reg [0:0] row_ref_audio;
    reg [7:0] row_gate_ref_id;
    reg [7:0] row_audio_ref_id;
    reg [15:0] row_gate_count;
    reg [15:0] row_audio_count;
    reg [0:0] row_gate_event;
    reg [0:0] row_gate_edge;
    reg [7:0] row_event_id;
    reg [0:0] row_sample_valid;
    reg [13:0] row_pcm;
    reg [0:0] row_take;

    reg core_clk = 0;
    always #5 core_clk = ~core_clk;
    reg gate_clk = 0;
    always #12.5 gate_clk = ~gate_clk;
    reg audio_clk = 0;
    always #20 audio_clk = ~audio_clk;
    reg [1023:0] input_path;
    reg [1023:0] wave_path;
    integer trace;
    integer read_fields;
    integer timestamp_ns;
    integer previous_ns;
    integer rows;

    always @(ref_gate) begin
        #0.001;
        $display("raw group=0 ns=%0d ref_gate=%0d gate_ref_id=%0d gate_count=%0d", $time, ref_gate, gate_ref_id, gate_count);
    end
    always @(ref_audio) begin
        #0.001;
        $display("raw group=1 ns=%0d ref_audio=%0d audio_ref_id=%0d audio_count=%0d", $time, ref_audio, audio_ref_id, audio_count);
    end
    always @(gate_event) begin
        #0.001;
        $display("raw group=2 ns=%0d gate_event=%0d gate_edge=%0d event_id=%0d gate_count=%0d", $time, gate_event, gate_edge, event_id, gate_count);
    end
    always @(reset_audio or take) begin
        #0.001;
        $display("raw group=3 ns=%0d reset_audio=%0d take=%0d", $time, reset_audio, take);
    end

    initial begin
        reset_core = 0;
        reset_gate = 0;
        reset_audio = 0;
        ref_gate = 0;
        ref_audio = 0;
        gate_ref_id = 0;
        audio_ref_id = 0;
        gate_count = 0;
        audio_count = 0;
        gate_event = 0;
        gate_edge = 0;
        event_id = 0;
        sample_valid = 0;
        pcm = 0;
        take = 0;
        rows = 0;
        previous_ns = 0;
        if (!$value$plusargs("input=%s", input_path) || !$value$plusargs("wave=%s", wave_path))
            $finish_and_return(2);
        trace = $fopen(input_path, "r");
        if (trace == 0)
            $finish_and_return(3);
        $dumpfile(wave_path);
        $dumpvars(0, capture_tb);
        while (!$feof(trace)) begin
            read_fields = $fscanf(trace, "%d %h %h %h %h %h %h %h %h %h %h %h %h %h %h %h", timestamp_ns,
                       row_reset_core,
                       row_reset_gate,
                       row_reset_audio,
                       row_ref_gate,
                       row_ref_audio,
                       row_gate_ref_id,
                       row_audio_ref_id,
                       row_gate_count,
                       row_audio_count,
                       row_gate_event,
                       row_gate_edge,
                       row_event_id,
                       row_sample_valid,
                       row_pcm,
                       row_take);
            if (read_fields == 16) begin
                if (timestamp_ns < previous_ns)
                    $finish_and_return(4);
                #(timestamp_ns - previous_ns);
                previous_ns = timestamp_ns;
            reset_core = row_reset_core;
            reset_gate = row_reset_gate;
            reset_audio = row_reset_audio;
            ref_gate = row_ref_gate;
            ref_audio = row_ref_audio;
            gate_ref_id = row_gate_ref_id;
            audio_ref_id = row_audio_ref_id;
            gate_count = row_gate_count;
            audio_count = row_audio_count;
            gate_event = row_gate_event;
            gate_edge = row_gate_edge;
            event_id = row_event_id;
            sample_valid = row_sample_valid;
            pcm = row_pcm;
            take = row_take;
                rows = rows + 1;
            end else if (!$feof(trace))
                $finish_and_return(5);
        end
        $fclose(trace);
        if (rows == 0)
            $finish_and_return(6);
        #40;
        $display("capture_rows=%0d last_input_ns=%0d", rows, previous_ns);
        $finish;
    end
endmodule
