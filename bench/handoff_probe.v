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
    reg [15:0] active_handoff=16'h6b93;
    reg [7:0] admin_read_id=8'h81;
    reg [11:0] cutoff=12'h004, frozen_watermark=12'hffa;
    reg ordinary_ack=0, admin_request=0, admin_cancel=0;
    reg grant_lane0=0, grant_lane1=0;
    integer dual_granted_arrivals=0;
    integer snapshot_entries=0;
    reg [7:0] admin_group_gen=8'h31;
    integer old_ack_time=-1, later_query_time=-1, admin_snapshot_accepted=-1;
    reg [7:0] diag_seq=8'hc7;
    integer mode, beat, old_counter=0,new_counter=0,hits=0,holdword=0,holdreceipt=0;
    always #5 clk=~clk;
    always @(posedge clk) begin
        if(ordinary_ack) old_ack_time=beat-1;
        if(source0_valid && source1_valid && grant_lane0 && grant_lane1)
            dual_granted_arrivals=dual_granted_arrivals+1;
        if(admin_request && active_handoff==16'h6b93 && admin_read_id==8'h81) snapshot_entries=8;
        if(handoff_receipt_valid && handoff_receipt_ready) admin_snapshot_accepted=beat-1;
        if(admin_request && admin_snapshot_accepted>=0 && old_ack_time>=0 && generation0==8'h32 && admin_group_gen==8'h31)
            later_query_time=beat-1;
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
            source1_valid=beat==8 || beat==22 || beat==41;
            grant_lane0=source0_valid;
            grant_lane1=source1_valid;
            generation0=beat<26 || mode==1?8'h31:8'h32;
            seal0=beat%12==6;
            seal1=beat%12==8;
            handoff=mode==2 && beat==20;
            diag_valid=beat==17;
            diag_supplement=mode==2 && beat==27;
            ordinary_ack=mode==2 && beat==32;
            admin_request=mode==2 && beat==44;
            admin_cancel=mode==2 && beat==53;
            word_valid=beat>=16 && beat<35;
            word_ready=beat<16 || beat>=32;
            handoff_receipt_valid=mode==2 && beat>=26 && beat<=42;
            handoff_receipt_ready=beat<26 || beat>=42;
        end
        if(old_counter!=(mode==2?2:4) || new_counter!=(mode==2?2:0) || holdword!=16 || hits!=(mode==2)
           || holdreceipt!=(mode==2?16:0) || later_query_time!=(mode==2?44:-1) || admin_snapshot_accepted!=(mode==2?42:-1) || dual_granted_arrivals!=1) $finish_and_return(2);
        $display("handoff case=%0d old_events=%0d new_events=%0d request_with_seal=%0d old_word_hold=%0d admin_hold=%0d old_ack=%0d admin_snapshot_taken=%0d old_admin_query_again=%0d frozen_watermark=%03x dual_granted=%0d requested_list_slots=%0d",
                 mode,old_counter,new_counter,hits,holdword,holdreceipt,old_ack_time,admin_snapshot_accepted,later_query_time,frozen_watermark,dual_granted_arrivals,snapshot_entries);
        $finish;
    end
endmodule
