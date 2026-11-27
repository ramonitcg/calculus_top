`timescale 1ns / 1ps

module discrete_integrator #(
    parameter WIDTH    = 11, // Ancho de palabra ajustado a 11 bits
    parameter SHIFT_TS = 2   // Ts = 2^(-2) = 0.25s (óptimo para 11 bits)
)(
    input  wire                     clk,
    input  wire                     rst_n,
    input  wire                     sample_en,
    input  wire signed [WIDTH-1:0]  x_in,
    output reg  signed [WIDTH-1:0]  y_out
);

    reg signed [WIDTH-1:0] x_prev;

    wire signed [WIDTH:0]   sum_x;
    wire signed [WIDTH:0]   scaled_area;
    wire signed [WIDTH+1:0] next_acc;

    // Límites de saturación para 11 bits con signo: +1023 y -1024
    localparam signed [WIDTH-1:0] MAX_VAL = {1'b0, {(WIDTH-1){1'b1}}};
    localparam signed [WIDTH-1:0] MIN_VAL = {1'b1, {(WIDTH-1){1'b0}}};

    // Suma trapezoidal: x[n] + x[n-1]
    assign sum_x = $signed({x_in[WIDTH-1], x_in}) + $signed({x_prev[WIDTH-1], x_prev});

    // Escalamiento por (Ts / 2)
    assign scaled_area = sum_x >>> (SHIFT_TS + 1);

    // Acumulación
    assign next_acc = $signed({{2{y_out[WIDTH-1]}}, y_out}) + $signed({scaled_area[WIDTH], scaled_area});

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            x_prev <= {WIDTH{1'b0}};
            y_out  <= {WIDTH{1'b0}};
        end else if (sample_en) begin
            x_prev <= x_in;

            // Lógica de saturación
            if (next_acc > MAX_VAL)
                y_out <= MAX_VAL;
            else if (next_acc < MIN_VAL)
                y_out <= MIN_VAL;
            else
                y_out <= next_acc[WIDTH-1:0];
        end
    end

endmodule