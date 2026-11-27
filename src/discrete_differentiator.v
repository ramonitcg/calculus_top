`timescale 1ns / 1ps

module discrete_differentiator #(
    parameter WIDTH    = 11, // Ancho de palabra ajustado a 11 bits
    parameter SHIFT_TS = 2   // Ts = 2^(-2) = 0.25s -> Ganancia = 4
)(
    input  wire                     clk,
    input  wire                     rst_n,
    input  wire                     sample_en,
    input  wire signed [WIDTH-1:0]  x_in,
    output reg  signed [WIDTH-1:0]  y_out
);

    reg signed [WIDTH-1:0] x_prev;

    localparam EXT_WIDTH = WIDTH + SHIFT_TS + 1;
    
    wire signed [WIDTH:0]       diff_x;
    wire signed [EXT_WIDTH-1:0] scaled_diff;

    // Límites de saturación para 11 bits con signo: +1023 y -1024
    localparam signed [WIDTH-1:0] MAX_VAL = {1'b0, {(WIDTH-1){1'b1}}};
    localparam signed [WIDTH-1:0] MIN_VAL = {1'b1, {(WIDTH-1){1'b0}}};

    // Diferencia hacia atrás: x[n] - x[n-1]
    assign diff_x = $signed({x_in[WIDTH-1], x_in}) - $signed({x_prev[WIDTH-1], x_prev});

    // División por Ts (Multiplicación por 2^SHIFT_TS)
    assign scaled_diff = $signed({{(SHIFT_TS){diff_x[WIDTH]}}, diff_x}) <<< SHIFT_TS;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            x_prev <= {WIDTH{1'b0}};
            y_out  <= {WIDTH{1'b0}};
        end else if (sample_en) begin
            x_prev <= x_in;

            // Lógica de saturación
            if (scaled_diff > MAX_VAL)
                y_out <= MAX_VAL;
            else if (scaled_diff < MIN_VAL)
                y_out <= MIN_VAL;
            else
                y_out <= scaled_diff[WIDTH-1:0];
        end
    end

endmodule