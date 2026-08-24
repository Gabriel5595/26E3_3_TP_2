`timescale 1ns/1ps

module bram_sequencia_tb;

    reg        clk;
    reg        habilita_escrita;
    reg  [1:0] endereco_escrita;
    reg  [1:0] dado_escrita;
    reg        habilita_leitura;
    reg  [1:0] endereco_leitura;
    wire [1:0] dado_leitura;

    bram_sequencia #(.LARGURA_DADO(2), .PROFUNDIDADE(4)) u_bram (
        .clk(clk),
        .habilita_escrita(habilita_escrita),
        .endereco_escrita(endereco_escrita),
        .dado_escrita(dado_escrita),
        .habilita_leitura(habilita_leitura),
        .endereco_leitura(endereco_leitura),
        .dado_leitura(dado_leitura)
    );

    always #5 clk = ~clk;

    integer i;
    reg [1:0] sequencia_teste [0:3];

    initial begin
        $display("=== INICIO DA SIMULACAO: bram_sequencia_tb ===");
        clk = 0;
        habilita_escrita = 0;
        habilita_leitura = 0;
        endereco_escrita = 0;
        endereco_leitura = 0;
        dado_escrita = 0;

        sequencia_teste[0] = 2'd2;
        sequencia_teste[1] = 2'd0;
        sequencia_teste[2] = 2'd3;
        sequencia_teste[3] = 2'd1;

        $display("[PASSO 1] Iniciando fase de escrita da sequencia na BRAM...");
        @(negedge clk);
        for (i = 0; i < 4; i = i + 1) begin
            habilita_escrita = 1;
            endereco_escrita = i[1:0];
            dado_escrita     = sequencia_teste[i];
            $display("  -> Escrevendo endereco=%0d dado=%0d", endereco_escrita, dado_escrita);
            @(negedge clk);
        end
        habilita_escrita = 0;
        $display("[PASSO 1] Escrita concluida.");

        $display("[PASSO 2] Iniciando fase de leitura da BRAM...");
        for (i = 0; i < 4; i = i + 1) begin
            habilita_leitura = 1;
            endereco_leitura = i[1:0];
            @(negedge clk);
            habilita_leitura = 0;
            @(negedge clk);
            if (dado_leitura === sequencia_teste[i])
                $display("  -> Leitura endereco=%0d dado=%0d (OK, igual ao gravado)", i, dado_leitura);
            else
                $display("  -> Leitura endereco=%0d dado=%0d (ERRO, esperado %0d)", i, dado_leitura, sequencia_teste[i]);
        end

        $display("=== FIM DA SIMULACAO: bram_sequencia_tb ===");
        $finish;
    end

endmodule