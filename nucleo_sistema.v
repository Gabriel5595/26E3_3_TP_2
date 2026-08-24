module nucleo_sistema #(
    parameter LIMITE_ESTABILIDADE_BOTAO = 16'd50000,
    parameter LIMITE_CONTAGEM_TEMPO     = 25'd25_000_000
)(
    input  wire         clock_principal,
    input  wire         clock_derivado,
    input  wire         reset_bruto,
    input  wire [3:0]   botoes_brutos,
    output wire [3:0]   leds,
    output wire [6:0]   segmentos,
    output wire [47:0]  soma_total,
    output wire         soma_pronta
);

    wire reset_filtrado_n;
    debounce #(.LIMITE_ESTABILIDADE(LIMITE_ESTABILIDADE_BOTAO)) u_debounce_reset (
        .clk(clock_principal), .botao_bruto(reset_bruto), .botao_filtrado(reset_filtrado_n)
    );
    wire reset_filtrado = ~reset_filtrado_n;

    wire [3:0] botoes_filtrados_n;
    genvar indice_botao;
    generate
        for (indice_botao = 0; indice_botao < 4; indice_botao = indice_botao + 1) begin : gerador_debounce
            debounce #(.LIMITE_ESTABILIDADE(LIMITE_ESTABILIDADE_BOTAO)) u_debounce_botao (
                .clk(clock_principal), .botao_bruto(botoes_brutos[indice_botao]), .botao_filtrado(botoes_filtrados_n[indice_botao])
            );
        end
    endgenerate
    wire [3:0] botoes_filtrados = ~botoes_filtrados_n;

    reg [1:0] botao_identificado;
    reg       botao_valido_nivel;
    always @(*) begin
        casez (botoes_filtrados)
            4'b???1: begin botao_identificado = 2'd0; botao_valido_nivel = 1'b1; end
            4'b??10: begin botao_identificado = 2'd1; botao_valido_nivel = 1'b1; end
            4'b?100: begin botao_identificado = 2'd2; botao_valido_nivel = 1'b1; end
            4'b1000: begin botao_identificado = 2'd3; botao_valido_nivel = 1'b1; end
            default: begin botao_identificado = 2'd0; botao_valido_nivel = 1'b0; end
        endcase
    end

    reg botao_valido_nivel_anterior;
    always @(posedge clock_principal) begin
        botao_valido_nivel_anterior <= botao_valido_nivel;
    end
    wire botao_valido = botao_valido_nivel && !botao_valido_nivel_anterior;

    wire [2:0] estado_atual;
    wire [1:0] indice_passo;
    wire       habilita_contador;
    wire       tempo_esgotado;

    wire        habilita_escrita_mem;
    wire [1:0]  endereco_mem;
    wire [1:0]  dado_mem;
    wire        habilita_leitura_mem;
    wire        mac_limpar;
    wire        mac_valor_valido;
    wire [2:0]  mac_operando_b;
    wire        mac_saida_valida;

    fsm u_fsm (
        .clk(clock_principal),
        .reset(reset_filtrado),
        .botao_pressionado(botao_identificado),
        .botao_valido(botao_valido),
        .tempo_esgotado(tempo_esgotado),
        .mac_saida_valida(mac_saida_valida),
        .estado_atual(estado_atual),
        .indice_passo(indice_passo),
        .habilita_contador(habilita_contador),
        .habilita_escrita_mem(habilita_escrita_mem),
        .endereco_mem(endereco_mem),
        .dado_mem(dado_mem),
        .habilita_leitura_mem(habilita_leitura_mem),
        .mac_limpar(mac_limpar),
        .mac_valor_valido(mac_valor_valido),
        .mac_operando_b(mac_operando_b)
    );

    contador_tempo #(.LIMITE_CONTAGEM(LIMITE_CONTAGEM_TEMPO)) u_contador (
        .clk(clock_principal),
        .reset(reset_filtrado),
        .habilitado(habilita_contador),
        .tempo_esgotado(tempo_esgotado)
    );

    saida_leds u_saida_leds (
        .estado_atual(estado_atual),
        .indice_passo(indice_passo),
        .soma_baixa(soma_total[3:0]),
        .leds(leds)
    );

    display_status u_display_status (
        .estado_atual(estado_atual),
        .segmentos(segmentos)
    );

    wire [1:0] dado_lido_mem;
    bram_sequencia #(.LARGURA_DADO(2), .PROFUNDIDADE(4)) u_bram (
        .clk(clock_principal),
        .habilita_escrita(habilita_escrita_mem),
        .endereco_escrita(endereco_mem),
        .dado_escrita(dado_mem),
        .habilita_leitura(habilita_leitura_mem),
        .endereco_leitura(endereco_mem),
        .dado_leitura(dado_lido_mem)
    );

    reg       mac_valor_valido_atrasado;
    reg [2:0] mac_operando_b_atrasado;
    always @(posedge clock_principal) begin
        mac_valor_valido_atrasado <= mac_valor_valido;
        mac_operando_b_atrasado   <= mac_operando_b;
    end

    dsp_mac #(.LARGURA_OPERANDO(16), .LARGURA_ACUMULADOR(48)) u_dsp_mac (
        .clk(clock_principal),
        .limpar(mac_limpar),
        .valor_valido(mac_valor_valido_atrasado),
        .operando_a({14'd0, dado_lido_mem}),
        .operando_b({13'd0, mac_operando_b_atrasado}),
        .acumulador(soma_total),
        .saida_valida(mac_saida_valida)
    );

    assign soma_pronta = mac_saida_valida;

endmodule