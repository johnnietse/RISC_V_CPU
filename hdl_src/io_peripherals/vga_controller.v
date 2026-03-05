// ============================================================================
// Module:      vga_controller
// Description: VGA signal generator for 640x480 @ 60Hz.
//              TODO: Timing state machine is incomplete.
// Project:     MiniSRC Processor — ELEC 374
// ============================================================================

`include "vga_params.vh"

module vga_controller (
    input  wire        clk_50,
    input  wire        rst_n,
    input  wire [29:0] color_data_in,
    output wire [31:0] color_addr,
    output reg  [9:0]  vga_r,
    output reg  [9:0]  vga_g,
    output reg  [9:0]  vga_b,
    output wire        vga_clk,
    output wire        vga_blank,
    output wire        vga_hsync,
    output wire        vga_vsync,
    output wire        vga_sync
);

parameter WIDTH  = 16'd639;
parameter HEIGHT = 16'd479;

parameter SS_ACTIVE_VIDEO = 3'd0;
parameter SS_FRONT_PORCH  = 3'd1;
parameter SS_SYNC_PULSE   = 3'd2;
parameter SS_BACK_PORCH   = 3'd3;
parameter SS_BLANK        = 3'd4;

parameter VS_ACTIVE_VIDEO = 2'd0;
parameter VS_HSYNC        = 2'd1;
parameter VS_VSYNC        = 2'd2;

reg [1:0]  video_state, video_state_next;
reg [2:0]  h_state, v_state, h_state_next, v_state_next;
reg [15:0] pixel_x, pixel_y;

assign color_addr = {pixel_y, pixel_x};

wire [9:0] color_r = color_data_in[9:0];
wire [9:0] color_g = color_data_in[19:10];
wire [9:0] color_b = color_data_in[29:20];

reg clk_25;
always @(posedge clk_50 or negedge rst_n) begin
    if (!rst_n) clk_25 <= 1'b0;
    else        clk_25 <= ~clk_25;
end

assign vga_clk   = clk_25;
assign vga_blank  = 1'b1;
assign vga_hsync  = 1'b1;
assign vga_vsync  = 1'b1;
assign vga_sync   = 1'b0;

always @(posedge clk_25 or negedge rst_n) begin
    if (!rst_n) begin
        video_state <= VS_ACTIVE_VIDEO;
        h_state <= SS_ACTIVE_VIDEO;
        v_state <= SS_ACTIVE_VIDEO;
        pixel_x <= 16'd0;
        pixel_y <= 16'd0;
        vga_r <= 10'd0;
        vga_g <= 10'd0;
        vga_b <= 10'd0;
    end else begin
        video_state <= video_state_next;
        v_state     <= v_state_next;
        h_state     <= h_state_next;

        case (video_state)
            VS_ACTIVE_VIDEO: begin
                vga_r <= color_r;
                vga_g <= color_g;
                vga_b <= color_b;
                if (pixel_x == WIDTH) begin
                    pixel_x <= 16'd0;
                    if (pixel_y == HEIGHT) begin
                        pixel_y          <= 16'd0;
                        video_state_next <= VS_VSYNC;
                        v_state_next     <= SS_FRONT_PORCH;
                        h_state_next     <= SS_BLANK;
                    end else begin
                        pixel_y          <= pixel_y + 16'd1;
                        video_state_next <= VS_HSYNC;
                        v_state_next     <= SS_ACTIVE_VIDEO;
                        h_state_next     <= SS_FRONT_PORCH;
                    end
                end else begin
                    pixel_x          <= pixel_x + 16'd1;
                    video_state_next <= VS_ACTIVE_VIDEO;
                    v_state_next     <= SS_ACTIVE_VIDEO;
                    h_state_next     <= SS_ACTIVE_VIDEO;
                end
            end
            VS_VSYNC: begin
                vga_r <= 10'd0;
                vga_g <= 10'd0;
                vga_b <= 10'd0;
                video_state_next <= VS_ACTIVE_VIDEO;
                v_state_next     <= SS_ACTIVE_VIDEO;
                h_state_next     <= SS_ACTIVE_VIDEO;
            end
            VS_HSYNC: begin
                video_state_next <= VS_ACTIVE_VIDEO;
                v_state_next     <= SS_ACTIVE_VIDEO;
                h_state_next     <= SS_ACTIVE_VIDEO;
            end
            default: begin
                video_state_next <= VS_ACTIVE_VIDEO;
                v_state_next     <= SS_ACTIVE_VIDEO;
                h_state_next     <= SS_ACTIVE_VIDEO;
            end
        endcase
    end
end

endmodule
