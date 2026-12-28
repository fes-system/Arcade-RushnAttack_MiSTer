//----------------------------------
//  Dual-Port RAM for VIDEO
//----------------------------------
// Copyright (c) 2013,19 MiSTer-X

// FES: CPUCL and the high-score port previously selected different clocks
// for the same RAM. Replay the selected edge on the falling master edge;
// the video read forwards a simultaneous write, matching the original order.
module FES_MRAM4096 (
    input clk, input cpuclk, input cpu_ce,
    input [11:0] cpu_addr, input cpu_cs, input cpu_wr, input [7:0] cpu_data,
    input hs_access, input [11:0] hs_addr, input hs_wr, input [7:0] hs_data,
    output wire [7:0] port_data,
    input [11:0] video_addr, output wire [7:0] video_data
);
reg [7:0] core [0:4095];
reg [7:0] port_raw, video_raw, port_bypass_data, video_bypass_data;
reg port_bypass, video_bypass;
assign port_data = port_bypass ? port_bypass_data : port_raw;
assign video_data = video_bypass ? video_bypass_data : video_raw;
reg hs_before, cpu_was_low, cpu_edge, hs_wr_before, cpu_wr_before, cpu_cs_before;
reg [11:0] hs_addr_before, cpu_addr_before;
reg [7:0] hs_data_before, cpu_data_before;
always @(posedge clk) begin
    hs_before <= hs_access;
    cpu_was_low <= !cpuclk;
    cpu_edge <= cpu_ce;
    hs_addr_before <= hs_addr; hs_wr_before <= hs_wr; hs_data_before <= hs_data;
    cpu_addr_before <= cpu_addr; cpu_wr_before <= cpu_wr;
    cpu_cs_before <= cpu_cs; cpu_data_before <= cpu_data;
end
wire cpu_handoff = hs_before && !hs_access && cpu_was_low && cpu_edge && cpu_cs_before;
wire defer_cpu_write = cpu_handoff && !hs_wr_before && cpu_wr_before;
wire hs_edge = defer_cpu_write || (!cpu_handoff && (hs_before || (cpu_was_low && hs_access)));
wire cpu_edge_selected = (cpu_handoff && !defer_cpu_write) || (!hs_before && cpu_was_low && cpu_edge && !hs_access);
wire port_en = hs_edge || (cpu_edge_selected && cpu_cs_before);
wire [11:0] port_addr = hs_edge ? hs_addr_before : cpu_addr_before;
wire port_wr = hs_edge ? (hs_before ? hs_wr_before : hs_wr) : cpu_wr_before;
wire [7:0] port_in = hs_edge ? (hs_before ? hs_data_before : hs_data) : cpu_data_before;
// A release can generate an HS edge and a CPU edge together. Preserve a
// final HS write and replay it on the next otherwise-idle master edge.
// The high-score controller changes access on master rising edges only.
// A CPU handoff starts its high phase, leaving the next master edge idle
// even if high-score access immediately resumes; the pending write drains there.
reg pending_write = 1'b0;
reg [11:0] pending_addr;
reg [7:0] pending_data;
wire handoff_write = cpu_handoff && hs_wr_before;
wire handoff_overwritten = cpu_wr_before && cpu_addr_before == hs_addr_before;
wire defer_hs_write = handoff_write && !handoff_overwritten;
wire ram_write = pending_write || (port_en && port_wr);
wire [11:0] ram_write_addr = pending_write ? pending_addr : port_addr;
wire [7:0] ram_write_data = pending_write ? pending_data : port_in;
always @(negedge clk) begin
    // One write port lets Quartus infer the physical dual-port RAM.
    if (ram_write) core[ram_write_addr] <= ram_write_data;
    if (pending_write) pending_write <= 1'b0;
    else if (port_en) begin
        if (port_wr) begin end
        else begin
            port_raw <= core[ram_write_addr];
            port_bypass <= handoff_write && port_addr == hs_addr_before;
            port_bypass_data <= hs_data_before;
        end
    end
    if (defer_cpu_write) begin
        pending_write <= 1'b1;
        pending_addr <= cpu_addr_before;
        pending_data <= cpu_data_before;
    end else if (defer_hs_write) begin
        pending_write <= 1'b1;
        pending_addr <= hs_addr_before;
        pending_data <= hs_data_before;
    end
end
// Keep the video read in its own port process for dual-port RAM inference.
always @(negedge clk) begin
    video_raw <= core[video_addr];
    video_bypass <= 1'b1;
    if (defer_cpu_write && cpu_addr_before == video_addr)
        video_bypass_data <= cpu_data_before;
    else if (!pending_write && port_en && port_wr && port_addr == video_addr)
        video_bypass_data <= port_in;
    else if (handoff_write && hs_addr_before == video_addr)
        video_bypass_data <= hs_data_before;
    else if (pending_write && pending_addr == video_addr)
        video_bypass_data <= pending_data;
    else
        video_bypass <= 1'b0;
end
endmodule

module VRAM2048
(
	input					cl,
	input	 [10:0]		ad,
	input					en,
	input					wr,
	input   [7:0]		id,
	output reg [7:0]	od,

	input					clv,
	input  [10:0]		adv,
	output reg [7:0]	odv
);

reg [7:0] core [0:2047];

always @( posedge cl ) begin
	if (en) begin
		if (wr) core[ad] <= id;
		else od <= core[ad];
	end
end

always @( posedge clv ) begin
	odv <= core[adv];
end

endmodule

module VRAM32
(
	input					cl,
	input	  [4:0]		ad,
	input					en,
	input					wr,
	input   [7:0]		id,
	output reg [7:0]	od,

	input					clv,
	input   [4:0]		adv,
	output reg [7:0]	odv
);

reg [7:0] core [0:31];

always @( posedge cl ) begin
	if (en) begin
		if (wr) core[ad] <= id;
		else od <= core[ad];
	end
end

always @( posedge clv ) begin
	odv <= core[adv];
end

endmodule


// FES: LineBuf now infers the sprite RAM in fes_linebuf.v for Agilex 5.

