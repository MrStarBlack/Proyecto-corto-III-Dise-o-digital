`timescale 1ns/1ps

module tb_LecturaHexadecimal;

    //las entradas
    logic       clk;
    logic       reset;
    logic [1:0] PROD_SEL;
    logic [2:0] IN_COINS;
    logic       start;
    logic       restart;

    //las salidas
    logic [1:0] productoRegistrado;
    logic [2:0] coinsregistradas;
    logic       startTick;
    logic       restartTick;

    // la instancia del DUT 
    `ifdef POST_SYNTH
        GSR GSR (.GSRI(1'b1));
        LecturaHexadecimal dut (
            .clk(clk), .reset(reset),
            .PROD_SEL(PROD_SEL), .IN_COINS(IN_COINS),
            .start(start), .restart(restart),
            .productoRegistrado(productoRegistrado),
            .coinsregistradas(coinsregistradas),
            .startTick(startTick), .restartTick(restartTick)
        );
    `else
        LecturaHexadecimal #(3) dut (
            .clk(clk), .reset(reset),
            .PROD_SEL(PROD_SEL), .IN_COINS(IN_COINS),
            .start(start), .restart(restart),
            .productoRegistrado(productoRegistrado),
            .coinsregistradas(coinsregistradas),
            .startTick(startTick), .restartTick(restartTick)
        );
    `endif

    // reloj de 10 ns de periodo
    initial clk = 0;
    always #5 clk = ~clk;

    // muestra en la terminal cada vez que cambia una senal
    initial begin
        $monitor("t=%0t ns | rst=%b | PROD_SEL=%b IN_COINS=%0d | start=%b restart=%b || prodReg=%b coinsReg=%0d | startTick=%b restartTick=%b",
                 $time, reset, PROD_SEL, IN_COINS, start, restart,
                 productoRegistrado, coinsregistradas, startTick, restartTick);
    end

    // para generar el GTKWave
    initial begin
        $dumpfile("lectura.vcd");
        $dumpvars(0, LecturaHexadecimalTB);

        // reset inicial
        reset = 1; PROD_SEL = 2'b00; IN_COINS = 3'd0; start = 0; restart = 0;
        #20;
        reset = 0;

        //seleccionar producto B (01) y 3 monedas presionar start
        PROD_SEL = 2'b01;
        IN_COINS = 3'd3;
        #10;
        start = 1;
        #100;
        start = 0;
        #100;

        // mover switches sin presionar start
        PROD_SEL = 2'b10;
        IN_COINS = 3'd6;
        #40;

        // presionar restart
        restart = 1;
        #100;
        restart = 0;
        #100;

        $finish;
    end

endmodule