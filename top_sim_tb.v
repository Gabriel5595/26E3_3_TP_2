`timescale 1ns/1ps

module top_sim_tb;

    reg        reset_bruto;
    reg  [3:0] botoes_brutos;
    wire [3:0] leds;
    wire [6:0] segmentos;
    wire [47:0] soma_total;
    wire        soma_pronta;
    wire        pll_travado;

    top_sim #(
        .LIMITE_ESTABILIDADE_BOTAO(4),
        .LIMITE_CONTAGEM_TEMPO(6),
        .PERIODO_CLOCK_NS(50.0),
        .DIVISOR_PLL(2),
        .CICLOS_LOCK_PLL(4)
    ) u_top_sim (
        .reset_bruto(reset_bruto),
        .botoes_brutos(botoes_brutos),
        .leds(leds),
        .segmentos(segmentos),
        .soma_total(soma_total),
        .soma_pronta(soma_pronta),
        .pll_travado(pll_travado)
    );

    task pressionar_botao;
        input [1:0] indice;
        begin
            botoes_brutos = 4'b1111;
            botoes_brutos[indice] = 1'b0;
            #400;
            botoes_brutos = 4'b1111;
            #400;
        end
    endtask

    initial begin
        #200000;
        $display("!!! TIMEOUT DE SEGURANCA ATINGIDO, ENCERRANDO SIMULACAO !!!");
        $finish;
    end

    initial begin
        $display("=== INICIO DA SIMULACAO: top_sim_tb (sistema completo TP2) ===");
        reset_bruto   = 1'b0;
        botoes_brutos = 4'b1111;

        $display("[PASSO 1] Segurando reset ativo para estabilizar debounce e PLL...");
        #3000;
        reset_bruto = 1'b1;
        $display("[PASSO 2] Reset liberado em t=%0t. Aguardando PLL travar (lock)...", $time);

        wait (pll_travado == 1'b1);
        $display("[PASSO 3] PLL travada (lock=1) em t=%0t. Sistema pronto para operar.", $time);

        $display("[PASSO 4] Aguardando a FSM exibir a sequencia fixa nos LEDs...");
        #4000;

        $display("[PASSO 5] Digitando a sequencia correta: botao 2, botao 0, botao 3, botao 1.");
        pressionar_botao(2'd2);
        pressionar_botao(2'd0);
        pressionar_botao(2'd3);
        pressionar_botao(2'd1);

        $display("[PASSO 6] Sequencia correta digitada. FSM deve ter passado por SUCESSO (exibindo 'S').");

        wait (u_top_sim.u_nucleo.estado_atual == 3'b101);
        $display("[PASSO 7] FSM entrou em GRAVAR_MEMORIA em t=%0t.", $time);

        wait (u_top_sim.u_nucleo.estado_atual == 3'b110);
        $display("[PASSO 8] FSM entrou em CALCULAR_SOMA em t=%0t.", $time);

        wait (u_top_sim.u_nucleo.estado_atual == 3'b111);
        $display("[PASSO 9] FSM chegou ao estado PROCESSO_PRONTO em t=%0t.", $time);

        #300;
        $display("[PASSO 10] Resultado final do DSP (soma_total) = %0d", soma_total);
        $display("            Valor esperado = 2*1 + 0*2 + 3*3 + 1*4 = 15");
        $display("            LEDs = %b | Segmentos = %b", leds, segmentos);

        #500;
        $display("=== FIM DA SIMULACAO: top_sim_tb ===");
        $finish;
    end

endmodule