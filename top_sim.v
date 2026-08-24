module top_sim #(
    parameter LIMITE_ESTABILIDADE_BOTAO = 16'd50000,
    parameter LIMITE_CONTAGEM_TEMPO     = 25'd25_000_000,
    parameter PERIODO_CLOCK_NS          = 50.0,
    parameter DIVISOR_PLL               = 2,
    parameter CICLOS_LOCK_PLL           = 16
)(
    input  wire         reset_bruto,
    input  wire [3:0]   botoes_brutos,
    output wire [3:0]   leds,
    output wire [6:0]   segmentos,
    output wire [47:0]  soma_total,
    output wire         soma_pronta,
    output wire         pll_travado
);

    wire clock_principal;
    wire clock_derivado;

    pll_sim #(
        .PERIODO_CLOCK_NS(PERIODO_CLOCK_NS),
        .DIVISOR(DIVISOR_PLL),
        .CICLOS_LOCK(CICLOS_LOCK_PLL)
    ) u_pll_sim (
        .reset(1'b0),
        .clock_principal(clock_principal),
        .clock_derivado(clock_derivado),
        .travado(pll_travado)
    );

    wire reset_bruto_efetivo = reset_bruto & pll_travado;

    nucleo_sistema #(
        .LIMITE_ESTABILIDADE_BOTAO(LIMITE_ESTABILIDADE_BOTAO),
        .LIMITE_CONTAGEM_TEMPO(LIMITE_CONTAGEM_TEMPO)
    ) u_nucleo (
        .clock_principal(clock_principal),
        .clock_derivado(clock_derivado),
        .reset_bruto(reset_bruto_efetivo),
        .botoes_brutos(botoes_brutos),
        .leds(leds),
        .segmentos(segmentos),
        .soma_total(soma_total),
        .soma_pronta(soma_pronta)
    );

endmodule