`timescale 1ns/1ps

module pll_sim #(
    parameter PERIODO_CLOCK_NS = 50.0,
    parameter DIVISOR          = 2,
    parameter CICLOS_LOCK      = 16
)(
    input  wire reset,
    output reg  clock_principal,
    output reg  clock_derivado,
    output reg  travado
);

    integer contador_divisor;
    integer contador_lock;

    initial clock_principal = 1'b0;
    always #(PERIODO_CLOCK_NS/2) clock_principal = ~clock_principal;

    initial clock_derivado = 1'b0;
    always @(posedge clock_principal or posedge reset) begin
        if (reset) begin
            contador_divisor <= 0;
            clock_derivado   <= 1'b0;
        end else if (contador_divisor == (DIVISOR/2 - 1)) begin
            clock_derivado   <= ~clock_derivado;
            contador_divisor <= 0;
        end else begin
            contador_divisor <= contador_divisor + 1;
        end
    end

    initial travado = 1'b0;
    always @(posedge clock_principal or posedge reset) begin
        if (reset) begin
            contador_lock <= 0;
            travado       <= 1'b0;
        end else if (contador_lock < CICLOS_LOCK) begin
            contador_lock <= contador_lock + 1;
        end else begin
            travado <= 1'b1;
        end
    end

endmodule