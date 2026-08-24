module bram_sequencia #(
    parameter LARGURA_DADO  = 2,
    parameter PROFUNDIDADE  = 4
)(
    input  wire                         clk,
    input  wire                         habilita_escrita,
    input  wire [1:0]                   endereco_escrita,
    input  wire [LARGURA_DADO-1:0]      dado_escrita,
    input  wire                         habilita_leitura,
    input  wire [1:0]                   endereco_leitura,
    output reg  [LARGURA_DADO-1:0]      dado_leitura
);

    (* ram_style = "block_ram" *)
    reg [LARGURA_DADO-1:0] memoria [0:PROFUNDIDADE-1];

    always @(posedge clk) begin
        if (habilita_escrita)
            memoria[endereco_escrita] <= dado_escrita;
    end

    always @(posedge clk) begin
        if (habilita_leitura)
            dado_leitura <= memoria[endereco_leitura];
    end

endmodule