// SPDX-License-Identifier: GPL-3.0-or-later
// FES: infer the two banks of the sprite line buffer on Agilex 5.
module LineBuf (
    input wire WCL, WEN,
    input wire [9:0] WAD,
    input wire [3:0] WDT,
    input wire RCL, RWE,
    input wire [9:0] RAD,
    output reg [3:0] RDT
);
    // Both clocks are VCLKx8. The renderer and scanout use opposite banks.
    (* ramstyle = "no_rw_check" *) reg [3:0] pixels [0:1023];
    reg [3:0] pixel;
    integer i;
    initial begin
        for (i = 0; i < 1024; i = i + 1) pixels[i] = 4'd0;
        pixel = 4'd0;
        RDT = 4'd0;
    end

    always @(posedge WCL)
        if (WEN) pixels[WAD] <= WDT;

    // The scan port clears after use. Preserve write-through and the
    // extra output register of the original RAM.
    always @(posedge RCL) begin
        if (RWE) pixels[RAD] <= 4'd0;
        pixel <= RWE ? 4'd0 : pixels[RAD];
        RDT <= pixel;
    end
endmodule
