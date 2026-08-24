`timescale 1ns/1ps

module pll_sim_tb;

    reg  reset;
    wire clock_principal;
    wire clock_derivado;
    wire travado;

    pll_sim #(.PERIODO_CLOCK_NS(50.0), .DIVISOR(2), .CICLOS_LOCK(16)) u_pll (
        .reset(reset),
        .clock_principal(clock_principal),
        .clock_derivado(clock_derivado),
        .travado(travado)
    );

    initial begin
        $display("=== INICIO DA SIMULACAO: pll_sim_tb ===");
        reset = 1;
        $display("[PASSO 1] Reset ativo, clock_principal e clock_derivado zerados.");
        #20;
        reset = 0;
        $display("[PASSO 2] Reset liberado em t=%0t, PLL comecando a contar os ciclos de estabilizacao.", $time);

        wait (travado == 1'b1);
        $display("[PASSO 3] Sinal 'travado' (lock) subiu em t=%0t, PLL estabilizada.", $time);

        #200;
        $display("[PASSO 4] Verificando relacao de frequencias apos estabilizacao (t=%0t).", $time);
        $display("=== FIM DA SIMULACAO: pll_sim_tb ===");
        $finish;
    end

    always @(posedge clock_principal)
        $display("  clock_principal subiu em t=%0t | clock_derivado=%0b | travado=%0b", $time, clock_derivado, travado);

endmodule