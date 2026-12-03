module firmware_rom (
    input  wire        clk,
    input  wire [10:0] addr,
    output reg  [31:0] data
);
    (* rom_style = "block" *) reg [31:0] mem [0:2047];

    initial begin
        $readmemh("rom_init.hex", mem);
    end

    always @(posedge clk) begin
        data <= mem[addr];
    end
endmodule


module top (
    input  wire       clk_27m,
    input  wire       btn_rst_n,

    input  wire       ps2_kbd_clk,
    input  wire       ps2_kbd_dat,
    input  wire       ps2_mouse_clk,
    input  wire       ps2_mouse_dat,

    output wire       O_psram_ck,
    output wire       O_psram_cs_n,
    inout  wire [3:0] IO_psram_dq,

    output wire       tmds_clk_p,
    output wire       tmds_clk_n,
    output wire [2:0] tmds_d_p,
    output wire [2:0] tmds_d_n,

    output wire       audio_out,

    output wire [5:0] leds
);

    wire rst = ~btn_rst_n;

    wire clk_cpu;
    wire clk_pixel;
    wire clk_hdmi_serial;
    wire pll_lock;
    wire pll_hdmi_lock;

    rPLL #(
        .FCLKIN("27"),
        .IDIV_SEL(0),
        .FBDIV_SEL(3),
        .ODIV_SEL(8)
    ) u_pll (
        .CLKOUT(clk_cpu),
        .LOCK(pll_lock),
        .CLKIN(clk_27m),
        .RESET(rst),
        .RESET_P(1'b0),
        .CLKFB(1'b0),
        .FBDSEL(6'b0),
        .IDSEL(6'b0),
        .ODSEL(6'b0),
        .PSDA(4'b0),
        .DUTYDA(4'b0),
        .FDLY(4'b0)
    );

    rPLL #(
        .FCLKIN("27"),
        .IDIV_SEL(0),
        .FBDIV_SEL(4),
        .ODIV_SEL(4)
    ) u_pll_hdmi (
        .CLKOUT(clk_hdmi_serial),
        .LOCK(pll_hdmi_lock),
        .CLKIN(clk_27m),
        .RESET(rst),
        .RESET_P(1'b0),
        .CLKFB(1'b0),
        .FBDSEL(6'b0),
        .IDSEL(6'b0),
        .ODSEL(6'b0),
        .PSDA(4'b0),
        .DUTYDA(4'b0),
        .FDLY(4'b0)
    );

    assign clk_pixel = clk_27m;

    wire [7:0] kbd_data, mouse_data;
    wire       kbd_ready, mouse_ready;

    ps2_receiver u_kbd (
        .clk      (clk_cpu),
        .rst_n    (btn_rst_n),
        .ps2_clk  (ps2_kbd_clk),
        .ps2_data (ps2_kbd_dat),
        .rx_data  (kbd_data),
        .rx_ready (kbd_ready)
    );

    ps2_receiver u_mouse (
        .clk      (clk_cpu),
        .rst_n    (btn_rst_n),
        .ps2_clk  (ps2_mouse_clk),
        .ps2_data (ps2_mouse_dat),
        .rx_data  (mouse_data),
        .rx_ready (mouse_ready)
    );

    wire [31:0] ps2_mmio_rdata = {14'b0, mouse_ready, kbd_ready, mouse_data, kbd_data};

    wire [21:0] fb_addr;
    wire [15:0] fb_pixel;
    wire        fb_req;
    wire [15:0] rgb_video;
    wire        hsync, vsync, active_video;

    hdmi_framebuffer u_fb (
        .pixel_clk     (clk_pixel),
        .rst_n         (btn_rst_n),
        .fb_read_addr  (fb_addr),
        .fb_pixel_data (fb_pixel),
        .fb_req        (fb_req),
        .pixel_x       (),
        .pixel_y       (),
        .hsync         (hsync),
        .vsync         (vsync),
        .video_active  (active_video),
        .rgb_out       (rgb_video)
    );

    dvi_tx u_dvi (
        .pixel_clk  (clk_pixel),
        .serial_clk (clk_hdmi_serial),
        .rst        (rst),
        .rgb565     (rgb_video),
        .hsync      (hsync),
        .vsync      (vsync),
        .de         (active_video),
        .tmds_clk_p (tmds_clk_p),
        .tmds_clk_n (tmds_clk_n),
        .tmds_d_p   (tmds_d_p),
        .tmds_d_n   (tmds_d_n)
    );

    wire        arb_cmd_en, arb_we, psram_ready;
    wire [21:0] arb_addr;
    wire [31:0] arb_wdata, psram_rdata;

    psram_controller u_psram (
        .clk        (clk_cpu),
        .rst_n      (btn_rst_n),
        .cmd_en     (arb_cmd_en),
        .we         (arb_we),
        .addr       (arb_addr),
        .wdata      (arb_wdata),
        .rdata      (psram_rdata),
        .ready      (psram_ready),
        .psram_ce_n (O_psram_cs_n),
        .psram_sclk (O_psram_ck),
        .psram_sio  (IO_psram_dq)
    );

    wire [5:0]   core_req;
    wire [5:0]   core_we;
    wire [131:0] core_addr_packed;
    wire [191:0] core_wdata_packed;
    wire [31:0]  shared_rdata;
    wire [5:0]   core_grant;

    wire [5:0]  core_sound_we;
    wire [5:0]  core_gpu_we;
    wire [31:0] core0_wdata;

    genvar c;
    generate
    for (c = 0; c < 6; c = c + 1) begin : CORES
        wire [9:0] c_instr_addr;
        wire [31:0] c_rv_instr;
        wire [31:0] c_nex_instr;

        wire [31:0] c_mem_addr;
        wire [31:0] c_mem_wdata;
        wire        c_mem_we;
        wire [31:0] c_cpu_rdata;
        wire        c_psram_we;

        firmware_rom u_rom (
            .clk  (clk_cpu),
            .addr ({1'b0, c_instr_addr}),
            .data (c_rv_instr)
        );

        rv32_decoder u_dec (
            .rv_instr  (c_rv_instr),
            .nex_instr (c_nex_instr)
        );

        nex32_core u_core (
            .RST        (rst),
            .CLK        (clk_cpu),
            .instr_data (c_nex_instr),
            .mem_rdata  (c_cpu_rdata),
            .instr_addr (c_instr_addr),
            .mem_addr   (c_mem_addr),
            .mem_wdata  (c_mem_wdata),
            .mem_we     (c_mem_we)
        );

        mmio_decoder u_mmio (
            .mem_addr    (c_mem_addr),
            .mem_we      (c_mem_we),
            .psram_rdata (shared_rdata),
            .ps2_rdata   (ps2_mmio_rdata),
            .psram_we    (c_psram_we),
            .sound_we    (core_sound_we[c]),
            .gpu_we      (core_gpu_we[c]),
            .cpu_rdata   (c_cpu_rdata)
        );

        if (c == 0) begin : CORE0_TAP
            assign core0_wdata = c_mem_wdata;
        end

        assign core_addr_packed[c*22 +: 22]  = c_mem_addr[23:2];
        assign core_wdata_packed[c*32 +: 32] = c_mem_wdata;
        assign core_we[c]                    = c_psram_we;
        assign core_req[c]                   = c_psram_we | (|c_mem_addr);
    end
    endgenerate

    
    
    
    
    
    

    sound_core u_sound (
        .CLK       (clk_cpu),
        .RST       (rst),
        .sound_we  (core_sound_we[0]),
        .mem_wdata (core0_wdata),
        .audio_out (audio_out)
    );

    wire        gpu_req;
    wire [21:0] gpu_addr;
    wire [31:0] gpu_wdata;

    gpu_blitter u_gpu (
        .CLK       (clk_cpu),
        .RST       (rst),
        .gpu_we    (core_gpu_we[0]),
        .mem_wdata (core0_wdata),
        .gpu_req   (gpu_req),
        .gpu_addr  (gpu_addr),
        .gpu_wdata (gpu_wdata)
    );

    wire [5:0]   arb_cpu_req   = {gpu_req ? 1'b1      : core_req[5],           core_req[4:0]};
    wire [5:0]   arb_cpu_we    = {gpu_req ? 1'b1      : core_we[5],            core_we[4:0]};
    wire [131:0] arb_cpu_addr  = {gpu_req ? gpu_addr  : core_addr_packed[131:110],  core_addr_packed[109:0]};
    wire [191:0] arb_cpu_wdata = {gpu_req ? gpu_wdata : core_wdata_packed[191:160], core_wdata_packed[159:0]};

    bus_arbiter u_arbiter (
        .clk              (clk_cpu),
        .rst_n            (btn_rst_n),
        .hdmi_req         (fb_req),
        .hdmi_addr        (fb_addr),
        .hdmi_data        (fb_pixel),
        .cpu_req          (arb_cpu_req),
        .cpu_we           (arb_cpu_we),
        .cpu_addr_packed  (arb_cpu_addr),
        .cpu_wdata_packed (arb_cpu_wdata),
        .cpu_rdata        (shared_rdata),
        .cpu_grant        (core_grant),
        .psram_cmd_en     (arb_cmd_en),
        .psram_we         (arb_we),
        .psram_addr       (arb_addr),
        .psram_wdata      (arb_wdata),
        .psram_rdata      (psram_rdata),
        .psram_ready      (psram_ready)
    );

    assign leds[0] = ~core_grant[0];
    assign leds[1] = ~core_grant[1];
    assign leds[2] = ~core_grant[2];
    assign leds[3] = ~core_grant[3];
    assign leds[4] = ~gpu_req;
    assign leds[5] = ~kbd_ready;

endmodule
