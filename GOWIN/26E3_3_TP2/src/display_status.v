module display_status (
    input  wire [2:0] estado_atual,
    output reg  [6:0] segmentos
);

    localparam ERRO            = 3'b011;
    localparam SUCESSO         = 3'b100;
    localparam PROCESSO_PRONTO = 3'b111;

    always @(*) begin
        case (estado_atual)
            ERRO:            segmentos = ~7'b1111001;
            SUCESSO:         segmentos = ~7'b1101101;
            PROCESSO_PRONTO: segmentos = ~7'b1110011;
            default:         segmentos = ~7'b0000000;
        endcase
    end

endmodule