module saida_leds #(
    parameter TAMANHO_SEQUENCIA = 4
)(
    input  wire [2:0] estado_atual,
    input  wire [1:0] indice_passo,
    input  wire [3:0] soma_baixa,
    output reg  [3:0] leds
);

    localparam EXIBIR_SEQUENCIA = 3'b001;
    localparam SUCESSO          = 3'b100;
    localparam PROCESSO_PRONTO  = 3'b111;

    reg [1:0] sequencia_fixa [0:TAMANHO_SEQUENCIA-1];
    initial begin
        sequencia_fixa[0] = 2'd2;
        sequencia_fixa[1] = 2'd0;
        sequencia_fixa[2] = 2'd3;
        sequencia_fixa[3] = 2'd1;
    end

    always @(*) begin
        leds = 4'b0000;
        case (estado_atual)
            EXIBIR_SEQUENCIA: begin
                leds = 4'b0000;
                leds[sequencia_fixa[indice_passo]] = 1'b1;
            end
            SUCESSO:          leds = 4'b1111;
            PROCESSO_PRONTO:  leds = soma_baixa;
            default: leds = 4'b0000;
        endcase
    end

endmodule