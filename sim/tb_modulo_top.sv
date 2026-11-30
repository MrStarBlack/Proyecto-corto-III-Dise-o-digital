`timescale 1ns/1ps

module tb_modulo_top;

    logic clk, reset;
    logic [1:0] PROD_SEL;
    logic [2:0] IN_COINS;
    logic start, restart;

    logic led_entrega, led_agotado, led_vuelto;
    logic [2:0] led_prod;
    logic [6:0] seg;
    logic [3:0] dig;

    // Instancia del TOP
    TopMaquinaExpendedora #(
        .N_DEBOUNCE(3)
    ) dut (
        .clk(clk),
        .reset(reset),
        .PROD_SEL(PROD_SEL),
        .IN_COINS(IN_COINS),
        .start(start),
        .restart(restart),
        .led_entrega(led_entrega),
        .led_agotado(led_agotado),
        .led_vuelto(led_vuelto),
        .led_prod(led_prod),
        .seg(seg),
        .dig(dig)
    );

    // Reloj
    always #5 clk = ~clk;

    initial begin

        clk = 0;
        reset = 1;
        PROD_SEL = 0;
        IN_COINS = 0;
        start = 0;
        restart = 0;

        // Reinicio inicial
        #20;
        reset = 0;

        // Prueba 1: Producto A, precio 3, paga 3
        PROD_SEL = 2'b00;
        IN_COINS = 3'd3;

        #20;
        start = 1;
        #20;
        start = 0;

        #300;

        // Reiniciar
        restart = 1;
        #20;
        restart = 0;

        #100;

        // Prueba 2: Producto B, precio 5, paga 7
        PROD_SEL = 2'b01;
        IN_COINS = 3'd7;

        #20;
        start = 1;
        #20;
        start = 0;

        #300;

        // Reiniciar
        restart = 1;
        #20;
        restart = 0;

        #100;

        // Prueba 3: Producto C, precio 7, paga 3
        PROD_SEL = 2'b10;
        IN_COINS = 3'd3;

        #20;
        start = 1;
        #20;
        start = 0;

        #300;

        // Reiniciar
        restart = 1;
        #20;
        restart = 0;

        #100;

        $finish;

    end

endmodule