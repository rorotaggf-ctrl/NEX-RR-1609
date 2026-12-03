//  A testbench for mmio_decoder_tb
`timescale 1us/1ns

module mmio_decoder_tb;
    reg [31:0] mem_addr;
    reg mem_we;
    reg [31:0] psram_rdata;
    reg [31:0] ps2_rdata;
    wire psram_we;
    wire sound_we;
    wire gpu_we;
    wire [31:0] cpu_rdata;

  mmio_decoder mmio_decoder0 (
    .mem_addr(mem_addr),
    .mem_we(mem_we),
    .psram_rdata(psram_rdata),
    .ps2_rdata(ps2_rdata),
    .psram_we(psram_we),
    .sound_we(sound_we),
    .gpu_we(gpu_we),
    .cpu_rdata(cpu_rdata)
  );

    reg [131:0] patterns[0:3];
    integer i;

    initial begin
      patterns[0] = 132'b00000000000000000001000000000000_1_00010001000100010001000100010001_00100010001000100010001000100010_1_0_0_00010001000100010001000100010001;
      patterns[1] = 132'b00010000000000000000000000000100_0_00010001000100010001000100010001_00100010001000100010001000100010_0_0_0_00100010001000100010001000100010;
      patterns[2] = 132'b00100000000000000000000000001000_1_00010001000100010001000100010001_00100010001000100010001000100010_0_1_0_00010001000100010001000100010001;
      patterns[3] = 132'b00110000000000000000000000001100_1_00010001000100010001000100010001_00100010001000100010001000100010_0_0_1_00010001000100010001000100010001;

      for (i = 0; i < 4; i = i + 1)
      begin
        mem_addr = patterns[i][131:100];
        mem_we = patterns[i][99];
        psram_rdata = patterns[i][98:67];
        ps2_rdata = patterns[i][66:35];
        #10;
        if (patterns[i][34] !== 1'hx)
        begin
          if (psram_we !== patterns[i][34])
          begin
            $display("%d:psram_we: (assertion error). Expected %h, found %h", i, patterns[i][34], psram_we);
            $finish;
          end
        end
        if (patterns[i][33] !== 1'hx)
        begin
          if (sound_we !== patterns[i][33])
          begin
            $display("%d:sound_we: (assertion error). Expected %h, found %h", i, patterns[i][33], sound_we);
            $finish;
          end
        end
        if (patterns[i][32] !== 1'hx)
        begin
          if (gpu_we !== patterns[i][32])
          begin
            $display("%d:gpu_we: (assertion error). Expected %h, found %h", i, patterns[i][32], gpu_we);
            $finish;
          end
        end
        if (patterns[i][31:0] !== 32'hx)
        begin
          if (cpu_rdata !== patterns[i][31:0])
          begin
            $display("%d:cpu_rdata: (assertion error). Expected %h, found %h", i, patterns[i][31:0], cpu_rdata);
            $finish;
          end
        end
      end

      $display("All tests passed.");
    end
    endmodule
