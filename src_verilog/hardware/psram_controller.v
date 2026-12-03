module psram_controller (
    input  wire        clk,
    input  wire        rst_n,

    input  wire        cmd_en,
    input  wire        we,
    input  wire [21:0] addr,
    input  wire [31:0] wdata,
    output reg  [31:0] rdata,
    output reg         ready,

    output reg         psram_ce_n,
    output reg         psram_sclk,
    inout  wire [3:0]  psram_sio
);

    localparam IDLE  = 3'd0;
    localparam CMD   = 3'd1;
    localparam ADDR  = 3'd2;
    localparam DUMMY = 3'd3;
    localparam DATA  = 3'd4;
    localparam DONE  = 3'd5;

    reg [2:0]  state;
    reg [4:0]  step;
    reg [3:0]  sio_out;
    reg        sio_oe;
    reg [23:0] addr_shift;
    reg [31:0] wdata_shift;

    assign psram_sio = sio_oe ? sio_out : 4'bzzzz;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state       <= IDLE;
            step        <= 5'd0;
            psram_ce_n  <= 1'b1;
            psram_sclk  <= 1'b0;
            sio_oe      <= 1'b0;
            ready       <= 1'b0;
            rdata       <= 32'd0;
            addr_shift  <= 24'd0;
            wdata_shift <= 32'd0;
        end else begin
            ready <= 1'b0;
            case (state)
                IDLE: begin
                    psram_ce_n <= 1'b1;
                    psram_sclk <= 1'b0;
                    sio_oe     <= 1'b0;
                    step       <= 5'd0;
                    if (cmd_en) begin
                        psram_ce_n  <= 1'b0;
                        addr_shift  <= {2'b00, addr};
                        wdata_shift <= wdata;
                        state       <= CMD;
                    end
                end

                CMD: begin
                    sio_oe     <= 1'b1;
                    psram_sclk <= ~psram_sclk;
                    if (!psram_sclk) begin
                        sio_out <= we ? (step == 0 ? 4'h3 : 4'h8) : (step == 0 ? 4'hE : 4'hB);
                    end else begin
                        step <= step + 1'b1;
                        if (step == 5'd1) begin
                            step  <= 5'd0;
                            state <= ADDR;
                        end
                    end
                end

                ADDR: begin
                    psram_sclk <= ~psram_sclk;
                    if (!psram_sclk) begin
                        sio_out    <= addr_shift[23:20];
                        addr_shift <= {addr_shift[19:0], 4'b0};
                    end else begin
                        step <= step + 1'b1;
                        if (step == 5'd5) begin
                            step  <= 5'd0;
                            state <= we ? DATA : DUMMY;
                        end
                    end
                end

                DUMMY: begin
                    sio_oe     <= 1'b0;
                    psram_sclk <= ~psram_sclk;
                    if (psram_sclk) begin
                        step <= step + 1'b1;
                        if (step == 5'd5) begin
                            step  <= 5'd0;
                            state <= DATA;
                        end
                    end
                end

                DATA: begin
                    psram_sclk <= ~psram_sclk;
                    if (we) begin
                        sio_oe <= 1'b1;
                        if (!psram_sclk) begin
                            sio_out     <= wdata_shift[31:28];
                            wdata_shift <= {wdata_shift[27:0], 4'b0};
                        end
                    end else begin
                        sio_oe <= 1'b0;
                        if (psram_sclk)
                            rdata <= {rdata[27:0], psram_sio};
                    end

                    if (psram_sclk) begin
                        step <= step + 1'b1;
                        if (step == 5'd7) begin
                            state <= DONE;
                        end
                    end
                end

                DONE: begin
                    psram_ce_n <= 1'b1;
                    psram_sclk <= 1'b0;
                    ready      <= 1'b1;
                    state      <= IDLE;
                end
            endcase
        end
    end

endmodule