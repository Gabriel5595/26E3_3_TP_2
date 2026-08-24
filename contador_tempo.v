module contador_tempo #(
    parameter LIMITE_CONTAGEM = 25'd25_000_000
)(
    input  wire clk,
    input  wire reset,
    input  wire habilitado,
    output reg  tempo_esgotado
);

    reg [24:0] contagem;

    always @(posedge clk) begin
        if (reset || !habilitado) begin
            contagem       <= 25'd0;
            tempo_esgotado <= 1'b0;
        end else if (contagem == LIMITE_CONTAGEM) begin
            contagem       <= 25'd0;
            tempo_esgotado <= 1'b1;
        end else begin
            contagem       <= contagem + 1'b1;
            tempo_esgotado <= 1'b0;
        end
    end

endmodule