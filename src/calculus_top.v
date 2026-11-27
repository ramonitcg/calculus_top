						`timescale 1ns / 1ps

module calculus_top #(
    parameter WIDTH    = 11, // Bus de datos de 11 bits
    parameter SHIFT_TS = 2   // Parámetro compartido de muestreo
)(
    input  wire                     clk,
    input  wire                     rst_n,
    input  wire                     sample_en, // Pulso de habilitación de muestreo
    input  wire                     op_sel,    // 0: Integral | 1: Derivada
    input  wire signed [WIDTH-1:0]  x_in,      // Entrada de 11 bits con signo
    output wire signed [WIDTH-1:0]  y_out      // Salida seleccionada de 11 bits con signo
);

    // Cables internos para conectar las salidas de cada bloque
    wire signed [WIDTH-1:0] y_int_wire;
    wire signed [WIDTH-1:0] y_diff_wire;

    // Instancia del bloque Integrador
    discrete_integrator #(
        .WIDTH(WIDTH),
        .SHIFT_TS(SHIFT_TS)
    ) u_integrator (
        .clk(clk),
        .rst_n(rst_n),
        .sample_en(sample_en),
        .x_in(x_in),
        .y_out(y_int_wire)
    );

    // Instancia del bloque Derivador
    discrete_differentiator #(
        .WIDTH(WIDTH),
        .SHIFT_TS(SHIFT_TS)
    ) u_differentiator (
        .clk(clk),
        .rst_n(rst_n),
        .sample_en(sample_en),
        .x_in(x_in),
        .y_out(y_diff_wire)
    );

    // Multiplexor de salida controlado por op_sel
    assign y_out = (op_sel == 1'b0) ? y_int_wire : y_diff_wire;

endmodule