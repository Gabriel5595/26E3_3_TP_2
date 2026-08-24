module top #(
    parameter LIMITE_ESTABILIDADE_BOTAO = 16'd50000,
    parameter LIMITE_CONTAGEM_TEMPO     = 25'd25_000_000
)(
    input  wire         clk,
    input  wire         reset_bruto,
    input  wire [3:0]   botoes_brutos,
    output wire [3:0]   leds,
    output wire [6:0]   segmentos
);

    wire clock_principal;
    wire clock_derivado;
    wire pll_travado;

    Gowin_rPLL u_pll (
        .clkin(clk),
        .reset(1'b0),
        .clkout(clock_principal),
        .clkoutd(clock_derivado),
        .lock(pll_travado)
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
        .soma_total(),
        .soma_pronta()
    );

endmodule