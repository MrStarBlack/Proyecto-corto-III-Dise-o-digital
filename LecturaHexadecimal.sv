`timescale 1ns/1ps  //para fines simulativos

module LecturaHexadecimal  #(parameter N=19) (
    //primero las entradas
    input logic clk,
    input logic reset,
    input logic[1:0] PROD_SEL,
    input logic[3:0] IN_COINS,
    input logic start,
    input logic restart,

    //luego las salidas
    output logic[1:0] productoRegistrado,
    output logic[3:0] coinsregistradas,
    output logic startTick,
    output logic restartTick
);

//ocupo un bus para conectar el flopren 
logic[3:0] productobus;             
logic[3:0] coinsbus;

//instancias del Debouncer que saque del capitulo 4, 33. 
Debounce #(N) db_start (clk, reset, start, , startTick);          //en caso de presionarse "start"
Debounce #(N) db_restart (clk, reset, restart, , restartTick);         //en caso de presionarse "restart"

//instancia del flopren que saque del capitulo 4, 20. Ocupo dos, una para el producto y otro para las coins
flopren registroProducto (clk, reset, startTick, {2'b00, PROD_SEL}, productobus);
flopren registroCoins (clk, reset, startTick, {1'b0,  IN_COINS}, coinsbus);

//seleccionar los bits
assign productoRegistrado = productobus[1:0];
assign coinsregistradas   = coinsbus[2:0];
endmodule


module flopren (                                    //esta plantilla la saque del capitulo 4, 33
    input  logic       clk,
    input  logic       reset,
    input  logic       en,
    input  logic [3:0] d,
    output logic [3:0] q
);
    // enable and asynchronous reset
    always_ff @(posedge clk, posedge reset)
        if (reset)   q <= 4'b0;
        else if (en) q <= d;
endmodule
        if (reset)   q <= 4'b0;
        else if (en) q <= d;
endmodule
