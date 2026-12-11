`timescale 1ns/1ps
module bench_source;
    reg clk=0, word_ready=0, event_valid=0, manual_valid=0, manual_update=0, seal=0;
    reg [11:0] timestamp=12'hff8;
    reg [7:0] generation=4;
    integer beat,mode,ordinary=0,manual=0,service=0;
    always #5 clk=~clk;
    initial begin
        if (!$value$plusargs("case=%d",mode)) $finish_and_return(1);
        $dumpfile("build/source.vcd");
        $dumpvars(1,bench_source);
        for (beat=0;beat<120;beat=beat+1) begin
            @(negedge clk);
            timestamp=timestamp+1;
            word_ready=beat%40>=16;
            event_valid=beat%2==0;
            if (event_valid) ordinary=ordinary+1;
            manual_valid=beat%24==0;
            if (manual_valid) manual=manual+1;
            manual_update=mode==3 && beat%48==8;
            if (word_ready) service=service+1;
            if (mode==2 && beat==27) generation=5;
            seal=beat%12==5;
        end
        if (ordinary!=60 || manual!=5 || service!=72) $finish_and_return(2);
        $display("case=%0d ordinary=%0d manual=%0d output_available=%0d generation=%0d",
                 mode,ordinary,manual,service,generation);
        $finish;
    end
endmodule
