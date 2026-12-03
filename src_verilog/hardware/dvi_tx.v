module tmds_encoder (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] data,
    input  wire [1:0] ctrl,
    input  wire       de,
    output reg  [9:0] tmds
);
    wire [3:0] n1_d = data[0] + data[1] + data[2] + data[3] +
                      data[4] + data[5] + data[6] + data[7];
    wire use_xnor = (n1_d > 4'd4) || (n1_d == 4'd4 && data[0] == 1'b0);

    wire [8:0] q_m;
    assign q_m[0] = data[0];
    assign q_m[1] = use_xnor ? ~(q_m[0] ^ data[1]) : (q_m[0] ^ data[1]);
    assign q_m[2] = use_xnor ? ~(q_m[1] ^ data[2]) : (q_m[1] ^ data[2]);
    assign q_m[3] = use_xnor ? ~(q_m[2] ^ data[3]) : (q_m[2] ^ data[3]);
    assign q_m[4] = use_xnor ? ~(q_m[3] ^ data[4]) : (q_m[3] ^ data[4]);
    assign q_m[5] = use_xnor ? ~(q_m[4] ^ data[5]) : (q_m[4] ^ data[5]);
    assign q_m[6] = use_xnor ? ~(q_m[5] ^ data[6]) : (q_m[5] ^ data[6]);
    assign q_m[7] = use_xnor ? ~(q_m[6] ^ data[7]) : (q_m[6] ^ data[7]);
    assign q_m[8] = ~use_xnor;

    wire [3:0] n1_qm = q_m[0] + q_m[1] + q_m[2] + q_m[3] +
                       q_m[4] + q_m[5] + q_m[6] + q_m[7];
    wire [3:0] n0_qm = 4'd8 - n1_qm;

    reg signed [4:0] dc_bias;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            dc_bias <= 5'sd0;
            tmds    <= 10'b1101010100;
        end else if (!de) begin
            dc_bias <= 5'sd0;
            case (ctrl)
                2'b00: tmds <= 10'b1101010100;
                2'b01: tmds <= 10'b0010101011;
                2'b10: tmds <= 10'b0101010100;
                2'b11: tmds <= 10'b1010101011;
            endcase
        end else begin
            if (dc_bias == 5'sd0 || n1_qm == n0_qm) begin
                tmds[9]   <= ~q_m[8];
                tmds[8]   <= q_m[8];
                tmds[7:0] <= q_m[8] ? q_m[7:0] : ~q_m[7:0];
                if (q_m[8] == 1'b0)
                    dc_bias <= dc_bias + $signed({1'b0, n0_qm}) - $signed({1'b0, n1_qm});
                else
                    dc_bias <= dc_bias + $signed({1'b0, n1_qm}) - $signed({1'b0, n0_qm});
            end else if ((dc_bias > 5'sd0 && n1_qm > n0_qm) ||
                         (dc_bias < 5'sd0 && n0_qm > n1_qm)) begin
                tmds[9]   <= 1'b1;
                tmds[8]   <= q_m[8];
                tmds[7:0] <= ~q_m[7:0];
                dc_bias   <= dc_bias + (q_m[8] ? 5'sd2 : 5'sd0) +
                             $signed({1'b0, n0_qm}) - $signed({1'b0, n1_qm});
            end else begin
                tmds[9]   <= 1'b0;
                tmds[8]   <= q_m[8];
                tmds[7:0] <= q_m[7:0];
                dc_bias   <= dc_bias - (~q_m[8] ? 5'sd2 : 5'sd0) +
                             $signed({1'b0, n1_qm}) - $signed({1'b0, n0_qm});
            end
        end
    end
endmodule


module dvi_tx (
    input  wire        pixel_clk,
    input  wire        serial_clk,
    input  wire        rst,
    input  wire [15:0] rgb565,
    input  wire        hsync,
    input  wire        vsync,
    input  wire        de,
    output wire        tmds_clk_p,
    output wire        tmds_clk_n,
    output wire [2:0]  tmds_d_p,
    output wire [2:0]  tmds_d_n
);
    wire [7:0] red   = {rgb565[15:11], rgb565[15:13]};
    wire [7:0] green = {rgb565[10:5],  rgb565[10:9]};
    wire [7:0] blue  = {rgb565[4:0],   rgb565[4:2]};

    wire [9:0] tmds_r, tmds_g, tmds_b;

    tmds_encoder enc_b (.clk(pixel_clk), .rst(rst), .data(blue),  .ctrl({vsync, hsync}), .de(de), .tmds(tmds_b));
    tmds_encoder enc_g (.clk(pixel_clk), .rst(rst), .data(green), .ctrl(2'b00),          .de(de), .tmds(tmds_g));
    tmds_encoder enc_r (.clk(pixel_clk), .rst(rst), .data(red),   .ctrl(2'b00),          .de(de), .tmds(tmds_r));

    wire ser_b, ser_g, ser_r, ser_clk;

    OSER10 ser_inst_b (.Q(ser_b),   .D0(tmds_b[0]), .D1(tmds_b[1]), .D2(tmds_b[2]), .D3(tmds_b[3]), .D4(tmds_b[4]), .D5(tmds_b[5]), .D6(tmds_b[6]), .D7(tmds_b[7]), .D8(tmds_b[8]), .D9(tmds_b[9]), .PCLK(pixel_clk), .FCLK(serial_clk), .RESET(rst));
    OSER10 ser_inst_g (.Q(ser_g),   .D0(tmds_g[0]), .D1(tmds_g[1]), .D2(tmds_g[2]), .D3(tmds_g[3]), .D4(tmds_g[4]), .D5(tmds_g[5]), .D6(tmds_g[6]), .D7(tmds_g[7]), .D8(tmds_g[8]), .D9(tmds_g[9]), .PCLK(pixel_clk), .FCLK(serial_clk), .RESET(rst));
    OSER10 ser_inst_r (.Q(ser_r),   .D0(tmds_r[0]), .D1(tmds_r[1]), .D2(tmds_r[2]), .D3(tmds_r[3]), .D4(tmds_r[4]), .D5(tmds_r[5]), .D6(tmds_r[6]), .D7(tmds_r[7]), .D8(tmds_r[8]), .D9(tmds_r[9]), .PCLK(pixel_clk), .FCLK(serial_clk), .RESET(rst));
    OSER10 ser_inst_c (.Q(ser_clk), .D0(1'b1),      .D1(1'b1),      .D2(1'b1),      .D3(1'b1),      .D4(1'b1),      .D5(1'b0),      .D6(1'b0),      .D7(1'b0),      .D8(1'b0),      .D9(1'b0),      .PCLK(pixel_clk), .FCLK(serial_clk), .RESET(rst));

            TLVDS_OBUF obuf_b (.I(ser_b),   .O(tmds_d_p[0]), .OB(tmds_d_n[0]));
    TLVDS_OBUF obuf_g (.I(ser_g),   .O(tmds_d_p[1]), .OB(tmds_d_n[1]));
    TLVDS_OBUF obuf_r (.I(ser_r),   .O(tmds_d_p[2]), .OB(tmds_d_n[2]));
    TLVDS_OBUF obuf_c (.I(ser_clk), .O(tmds_clk_p),  .OB(tmds_clk_n));
endmodule


