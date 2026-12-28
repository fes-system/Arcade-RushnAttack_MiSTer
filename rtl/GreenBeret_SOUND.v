/********************************************************
	FPGA Implimentation of "Green Beret"  (Sound Part)
*********************************************************/
// Copyright (c) 2013 MiSTer-X

module SOUND
(
	input				dacclk,
	input				reset,

	output  [7:0]	SNDOUT,

	input				CPUCL,
	input				CPUMX,
	input	 [15:0]	CPUAD,
	input				CPUWR,
	input	  [7:0]	CPUWD,

	input				pause
);

wire CS_SNDLC = ( CPUAD[15:8] == 8'hF2 ) & CPUMX & CPUWR;
wire CS_SNDWR = ( CPUAD[15:8] == 8'hF4 ) & CPUMX;

reg [7:0] SNDLATCH;
always @( posedge CPUCL or posedge reset ) begin
	if (reset) SNDLATCH <= 0;
	else begin
		if ( CS_SNDLC ) SNDLATCH <= CPUWD;
	end
end

// FES: preserve the fractional oscillator phase while using its rising
// transitions as enables on the master clock's falling edge.
wire sndclk, snd_tick;
sndclkgen scgen( dacclk, sndclk, snd_tick );


wire [3:0] sndmask = pause ? 4'b0000 : 4'b1111;
SN76496 sgn( dacclk, snd_tick, CPUCL, reset, CS_SNDWR, CPUWR, SNDLATCH, sndmask, SNDOUT, , );

endmodule


/*
   Clock Generator
     in: 50000000Hz -> out: 1600000Hz
*/
module sndclkgen( input in, output reg out = 1'b0, output reg tick = 1'b0 );
reg [6:0] count = 7'd0;
always @( posedge in ) begin
        tick <= (count > 7'd117) && !out;
        if (count > 7'd117) begin
                count <= count - 7'd117;
                out <= ~out;
        end
        else count <= count + 7'd8;
end
endmodule
