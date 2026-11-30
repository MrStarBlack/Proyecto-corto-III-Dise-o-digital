`timescale 1ns/1ps

module tb_DecodificadorDisplay;

    logic clk, reset;
    logic [1:0] modo, productoRegistrado;
    logic [5:0] monto;
    logic [4:0] vuelto;
    logic [6:0] seg;
    logic [3:0] dig;

    integer errores = 0;

    DecodificadorDisplay uut (
        .clk(clk),
        .reset(reset),
        .modo(modo),
        .productoRegistrado(productoRegistrado),
        .monto(monto),
        .vuelto(vuelto),
        .seg(seg),
        .dig(dig)
    );

     //  GTKWave
    initial begin
        $dumpfile("DecodificadorDisplay.vcd");
        $dumpvars(0, tb_DecodificadorDisplay);
    end
    
    always #5 clk = ~clk;

    // Esperar hasta que se seleccione un display
    task revisar(input [1:0] posicion,
                 input [6:0] esperado_seg,
                 input [3:0] esperado_dig);
        begin
            while (uut.sel != posicion)
                @(negedge clk);

            @(posedge clk);
            #1;

            if (seg != esperado_seg || dig != esperado_dig) begin
                $display("ERROR en display %d", posicion);
                errores = errores + 1;
            end
            else
                $display("Prueba correcta en display %d", posicion);
        end
    endtask

    initial begin
        clk = 0;
        reset = 1;
        modo = 0;
        productoRegistrado = 0;
        monto = 0;
        vuelto = 0;

        #20;
        reset = 0;

        // PRUEBA 1: Mostrar producto 3
        productoRegistrado = 2;
        modo = 2'b00;

        revisar(2'b11, 7'b1111001, 4'b1000);

        // PRUEBA 2: Mostrar monto 42
        monto = 42;
        modo = 2'b01;

        revisar(2'b10, 7'b0110011, 4'b0100);
        revisar(2'b11, 7'b1101101, 4'b1000);

        // PRUEBA 3: Mostrar vuelto 7
        vuelto = 7;
        modo = 2'b10;

        revisar(2'b10, 7'b0000000, 4'b0000);
        revisar(2'b11, 7'b1110000, 4'b1000);

        // PRUEBA 4: Apagar los displays
        modo = 2'b11;

        revisar(2'b00, 7'b0000000, 4'b0000);

        // Resultado final
        if (errores == 0)
            $display("TODAS LAS PRUEBAS FUERON CORRECTAS");
        else
            $display("CANTIDAD DE ERRORES: %d", errores);

        $finish;
    end

endmodule