`timescale 1ns/1ps
module handoff_probe;
    reg clk=0;
    reg source0_valid=0, source1_valid=0, seal0=0,seal1=0,handoff=0;
    reg [7:0] generation0=8'h31,generation1=8'h31;
    reg [11:0] sample_time=12'hff0, older_ts=12'hff8;
    reg [7:0] action=8'h72, old_action=8'h72;
    reg word_valid=0,word_ready=1;
    reg handoff_receipt_valid=0,handoff_receipt_ready=1;
    reg diag_valid=0,diag_supplement=0;
    reg [7:0] diag_seq=8'hc7;
    integer mode, beat, old_counter=0,new_counter=0,hits=0,holdword=0,holdreceipt=0;
    always #5 clk=~clk;
    always @(posedge clk) begin
        if(source0_valid && generation0==8'h31) old_counter=old_counter+1;
        if(source0_valid && generation0==8'h32) new_counter=new_counter+1;
        if(handoff && seal1 && !word_ready) hits=hits+1;
        if(word_valid && !word_ready) holdword=holdword+1;
        if(handoff_receipt_valid && !handoff_receipt_ready) holdreceipt=holdreceipt+1;
    end
    initial begin
        if(!$value$plusargs("handoff_case=%d",mode)) $finish_and_return(1);
        $dumpfile("build/handoff.vcd");
        $dumpvars(1,handoff_probe);
        for(beat=0;beat<105;beat=beat+1) begin
            @(negedge clk);
            sample_time=12'hff0+beat;
            source0_valid=(beat==6 || beat==18 || beat==26 || beat==41);
            source1_valid=beat==8 || beat==22 || beat==43;
            generation0=beat<26?8'h31:8'h32;
            seal0=beat%12==6;
            seal1=beat%12==8;
            handoff=mode==2 && beat==20;
            diag_valid=beat==17;
            diag_supplement=mode==2 && beat==27;
            word_valid=beat>=16 && beat<35;
            word_ready=beat<16 || beat>=32;
            handoff_receipt_valid=mode==2 && beat>=26 && beat<=42;
            handoff_receipt_ready=beat<26 || beat>=42;
        end
        if(old_counter!=2 || new_counter!=2 || holdword!=16 || hits!=(mode==2)
           || holdreceipt!=(mode==2?16:0)) $finish_and_return(2);
        $display("handoff case=%0d old_events=%0d new_events=%0d request_with_seal=%0d old_word_hold=%0d admin_hold=%0d",
                 mode,old_counter,new_counter,hits,holdword,holdreceipt);
        $finish;
    end
endmodule
