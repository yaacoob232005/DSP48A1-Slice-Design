module pipeline ( in, clk, CE, rst, sel, mux_out);
    parameter RSTTYPE = "SYNC";
    parameter WIDTH = 18;

    input [WIDTH-1:0] in;
    input clk, CE, rst, sel;
    output  [WIDTH-1:0] mux_out;

    reg [WIDTH-1:0] out_reg;

    generate
        if (RSTTYPE == "SYNC") begin : sync_reset_block
            always @(posedge clk) begin
                if (rst) begin
                    out_reg <= 0;
                end else if (CE) begin
                    out_reg <= in;
                end
            end
        end else if (RSTTYPE == "ASYNC") begin : async_reset_block
            always @(posedge clk or posedge rst) begin
                if (rst) begin
                    out_reg <= 0;
                end else if (CE) begin
                    out_reg <= in;
                end
            end
        end
    endgenerate

    assign mux_out = (sel == 1'b1) ? out_reg : in;

endmodule
