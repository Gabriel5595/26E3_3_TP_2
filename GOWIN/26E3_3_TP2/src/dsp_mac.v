module dsp_mac #(
    parameter LARGURA_OPERANDO   = 16,
    parameter LARGURA_ACUMULADOR = 48
)(
    input  wire                                   clk,
    input  wire                                   limpar,
    input  wire                                   valor_valido,
    input  wire signed [LARGURA_OPERANDO-1:0]     operando_a,
    input  wire signed [LARGURA_OPERANDO-1:0]     operando_b,
    output reg  signed [LARGURA_ACUMULADOR-1:0]   acumulador,
    output reg                                    saida_valida
);

    localparam LARGURA_PRODUTO = LARGURA_OPERANDO * 2;

    wire signed [LARGURA_PRODUTO-1:0] produto = operando_a * operando_b;

    wire signed [LARGURA_ACUMULADOR-1:0] produto_estendido =
        {{(LARGURA_ACUMULADOR-LARGURA_PRODUTO){produto[LARGURA_PRODUTO-1]}}, produto};

    always @(posedge clk) begin
        if (limpar) begin
            acumulador   <= 0;
            saida_valida <= 1'b0;
        end else begin
            if (valor_valido)
                acumulador <= acumulador + produto_estendido;
            saida_valida <= valor_valido;
        end
    end

endmodule