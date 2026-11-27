`default_nettype none

module tt_um_calculus_top #(
    parameter WIDTH    = 11,
    parameter SHIFT_TS = 2
)(
    input  wire [7:0] ui_in,    // Dedicated inputs
    output wire [7:0] uo_out,   // Dedicated outputs
    input  wire [7:0] uio_in,   // IOs: Input path
    output wire [7:0] uio_out,  // IOs: Output path
    output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
    input  wire       ena,      // always 1 when the design is powered, so you can ignore it
    input  wire       clk,      // clock
    input  wire       rst_n     // reset_n - low to reset
);

    // Reconstrucción de la entrada de 11 bits con signo: {uio_in[2:0], ui_in[7:0]}
    wire signed [WIDTH-1:0] x_in;
    wire                    op_sel;
    wire                    sample_en;
    wire signed [WIDTH-1:0] y_out;

    assign x_in      = {uio_in[2:0], ui_in[7:0]};
    assign op_sel    = uio_in[3];
    assign sample_en = uio_in[4];

    // Instancia del módulo Top-Level de cálculo discreto
    calculus_top #(
        .WIDTH(WIDTH),
        .SHIFT_TS(SHIFT_TS)
    ) u_calculus_top (
        .clk(clk),
        .rst_n(rst_n),
        .sample_en(sample_en),
        .op_sel(op_sel),
        .x_in(x_in),
        .y_out(y_out)
    );

    // Distribución de la salida de 11 bits con signo
    assign uo_out  = y_out[7:0];
    assign uio_out = {5'b00000, y_out[10:8]};
    assign uio_oe  = 8'b0000_0111; // uio[2:0] como salida, uio[7:3] como entrada

    // Evitar señales sin usar en lint/síntesis
    wire _unused = &{ena, uio_in[7:5], 1'b0};

endmodule
