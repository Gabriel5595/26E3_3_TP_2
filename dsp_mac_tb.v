`timescale 1ns/1ps

module dsp_mac_tb;

    reg                      clk;
    reg                      limpar;
    reg                      valor_valido;
    reg  signed [15:0]       operando_a;
    reg  signed [15:0]       operando_b;
    wire signed [47:0]       acumulador;
    wire                     saida_valida;

    dsp_mac #(.LARGURA_OPERANDO(16), .LARGURA_ACUMULADOR(48)) u_dsp_mac (
        .clk(clk),
        .limpar(limpar),
        .valor_valido(valor_valido),
        .operando_a(operando_a),
        .operando_b(operando_b),
        .acumulador(acumulador),
        .saida_valida(saida_valida)
    );

    always #5 clk = ~clk;

    integer i;
    reg [15:0] valores_sequencia [0:3];
    reg [15:0] pesos             [0:3];

    initial begin
        $display("=== INICIO DA SIMULACAO: dsp_mac_tb ===");
        clk          = 0;
        limpar       = 1;
        valor_valido = 0;
        operando_a   = 0;
        operando_b   = 0;

        valores_sequencia[0] = 16'd2; pesos[0] = 16'd1;
        valores_sequencia[1] = 16'd0; pesos[1] = 16'd2;
        valores_sequencia[2] = 16'd3; pesos[2] = 16'd3;
        valores_sequencia[3] = 16'd1; pesos[3] = 16'd4;

        $display("[PASSO 1] Limpando acumulador do DSP...");
        @(negedge clk);
        limpar = 0;
        $display("[PASSO 1] Acumulador limpo, iniciando envio dos operandos.");

        for (i = 0; i < 4; i = i + 1) begin
            operando_a   = valores_sequencia[i];
            operando_b   = pesos[i];
            valor_valido = 1;
            $display("[PASSO %0d] Enviando operando_a=%0d operando_b=%0d (valido=1)", i+2, operando_a, operando_b);
            @(negedge clk);
            $display("           Acumulador apos esta borda de clock = %0d", acumulador);
        end
        valor_valido = 0;

        $display("[PASSO 6] Resultado final acumulado = %0d (esperado = 2*1 + 0*2 + 3*3 + 1*4 = 15)", acumulador);
        $display("=== FIM DA SIMULACAO: dsp_mac_tb ===");
        $finish;
    end

endmodule