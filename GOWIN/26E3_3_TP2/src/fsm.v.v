module fsm #(
    parameter TAMANHO_SEQUENCIA = 4
)(
    input  wire         clk,
    input  wire         reset,
    input  wire [1:0]   botao_pressionado,
    input  wire         botao_valido,
    input  wire         tempo_esgotado,
    input  wire         mac_saida_valida,
    output reg  [2:0]   estado_atual,
    output reg  [1:0]   indice_passo,
    output reg          habilita_contador,
    output reg          habilita_escrita_mem,
    output reg  [1:0]   endereco_mem,
    output reg  [1:0]   dado_mem,
    output reg          habilita_leitura_mem,
    output reg          mac_limpar,
    output reg          mac_valor_valido,
    output reg  [2:0]   mac_operando_b
);

    reg meio_ciclo;

    localparam INICIALIZACAO    = 3'b000;
    localparam EXIBIR_SEQUENCIA = 3'b001;
    localparam AGUARDAR_ENTRADA = 3'b010;
    localparam ERRO             = 3'b011;
    localparam SUCESSO          = 3'b100;
    localparam GRAVAR_MEMORIA   = 3'b101;
    localparam CALCULAR_SOMA    = 3'b110;
    localparam PROCESSO_PRONTO  = 3'b111;

    reg [1:0] sequencia_fixa [0:TAMANHO_SEQUENCIA-1];
    initial begin
        sequencia_fixa[0] = 2'd2;
        sequencia_fixa[1] = 2'd0;
        sequencia_fixa[2] = 2'd3;
        sequencia_fixa[3] = 2'd1;
    end

    always @(posedge clk) begin
        if (reset) begin
            estado_atual          <= INICIALIZACAO;
            indice_passo          <= 2'd0;
            habilita_contador     <= 1'b0;
            habilita_escrita_mem  <= 1'b0;
            endereco_mem          <= 2'd0;
            dado_mem              <= 2'd0;
            habilita_leitura_mem  <= 1'b0;
            mac_limpar            <= 1'b1;
            mac_valor_valido      <= 1'b0;
            mac_operando_b        <= 3'd0;
            meio_ciclo            <= 1'b0;
        end else begin
            habilita_escrita_mem <= 1'b0;
            habilita_leitura_mem <= 1'b0;

            case (estado_atual)

                INICIALIZACAO: begin
                    indice_passo      <= 2'd0;
                    habilita_contador <= 1'b1;
                    mac_limpar        <= 1'b1;
                    estado_atual      <= EXIBIR_SEQUENCIA;
                end

                EXIBIR_SEQUENCIA: begin
                    habilita_contador <= 1'b1;
                    mac_limpar        <= 1'b1;
                    if (tempo_esgotado) begin
                        if (indice_passo == TAMANHO_SEQUENCIA-1) begin
                            indice_passo      <= 2'd0;
                            habilita_contador <= 1'b0;
                            estado_atual      <= AGUARDAR_ENTRADA;
                        end else begin
                            indice_passo <= indice_passo + 1'b1;
                        end
                    end
                end

                AGUARDAR_ENTRADA: begin
                    habilita_contador <= 1'b0;
                    mac_limpar        <= 1'b1;
                    if (botao_valido) begin
                        if (botao_pressionado == sequencia_fixa[indice_passo]) begin
                            if (indice_passo == TAMANHO_SEQUENCIA-1) begin
                                estado_atual <= SUCESSO;
                            end else begin
                                indice_passo <= indice_passo + 1'b1;
                            end
                        end else begin
                            estado_atual <= ERRO;
                        end
                    end
                end

                ERRO: begin
                end

                SUCESSO: begin
                    indice_passo <= 2'd0;
                    estado_atual <= GRAVAR_MEMORIA;
                end

                GRAVAR_MEMORIA: begin
                    habilita_escrita_mem <= 1'b1;
                    endereco_mem         <= indice_passo;
                    dado_mem             <= sequencia_fixa[indice_passo];
                    mac_limpar           <= 1'b1;
                    if (indice_passo == TAMANHO_SEQUENCIA-1) begin
                        indice_passo <= 2'd0;
                        estado_atual <= CALCULAR_SOMA;
                    end else begin
                        indice_passo <= indice_passo + 1'b1;
                    end
                end

                CALCULAR_SOMA: begin
                    habilita_leitura_mem <= 1'b1;
                    endereco_mem         <= indice_passo;
                    mac_operando_b       <= {1'b0, indice_passo} + 3'd1;
                    mac_valor_valido     <= 1'b1;
                    mac_limpar           <= 1'b0;

                    if (meio_ciclo == 1'b0) begin
                        meio_ciclo <= 1'b1;
                    end else begin
                        meio_ciclo <= 1'b0;
                        if (indice_passo == TAMANHO_SEQUENCIA-1) begin
                            estado_atual <= PROCESSO_PRONTO;
                        end else begin
                            indice_passo <= indice_passo + 1'b1;
                        end
                    end
                end

                PROCESSO_PRONTO: begin
                    mac_valor_valido     <= 1'b0;
                    habilita_leitura_mem <= 1'b0;
                end

                default: estado_atual <= INICIALIZACAO;

            endcase
        end
    end

endmodule