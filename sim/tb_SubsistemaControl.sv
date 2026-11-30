`timescale 1ns/1ps

module tb_SubsistemaControl;
    //entradas
    logic clk;
    logic reset;
    logic E;
    logic C;
    logic startTick;
    logic restartTick;

    // salidas 
    logic LE, LR, DS, VD;

    //para contar errores 
    int errors = 0;

    `ifdef POST_SYNTH
        GSR GSR (.GSRI(1'b1));
    `endif

    // instancia del modulo bajo prueba 
    SubsistemaControl dut (
        .clk         (clk),
        .reset       (reset),
        .E           (E),
        .C           (C),
        .startTick   (startTick),
        .restartTick (restartTick),
        .LE          (LE),
        .LR          (LR),
        .DS          (DS),
        .VD          (VD)
    );

    // el clock de simulacion 
    initial clk = 0;
    always #5 clk = ~clk;

    task check_outputs(input logic [3:0] expected, input string step_name);
        if ({LE, LR, DS, VD} !== expected) begin
            $display("[ERROR] %s | t=%0t ns | Esperado={LE,LR,DS,VD}=%b, Obtenido=%b",
                     step_name, $time, expected, {LE, LR, DS, VD});
            errors++;
        end else begin
            $display("[OK]    %s | t=%0t ns | {LE,LR,DS,VD}=%b",
                     step_name, $time, {LE, LR, DS, VD});
        end
    endtask


//para GTK wave
    initial begin
        $dumpfile("sim_control.vcd");
        $dumpvars(0, tb_SubsistemaControl);

//reset inicial
        reset = 1; E = 0; C = 0; startTick = 0; restartTick = 0;
        #12;
        check_outputs(4'b0000, "Reset global -> S0 (Reposo)");
        @(negedge clk);
        reset = 0;

    //caso credito insuficiente
        E = 1; C = 0; startTick = 1;
        @(negedge clk); // Pasa flanco positivo osea estado cero a uno
        startTick = 0;
        check_outputs(4'b0000, "Pulso startTick -> S1 (Seleccion)");

        @(negedge clk); // Pasa flanco positivo osea estado uno a dos
        check_outputs(4'b0100, "credito insuficiente S2 osea LR");

        @(negedge clk); // sin restartTick se mantiene en estado dos
        check_outputs(4'b0100, "S2 sin restartTick");

        restartTick = 1;
        @(negedge clk); // estado dos a estado cero
        restartTick = 0;
        check_outputs(4'b0000, "S0");

        //caso de producto sin stock

        E = 0; C = 1; startTick = 1;
        @(negedge clk); // estado cero a uno
        startTick = 0;
        @(negedge clk); // estado uno a estado dos
        check_outputs(4'b0100, "sin stock osea S2 LR");

        restartTick = 1;
        @(negedge clk); // estado dos a cero
        restartTick = 0;
        check_outputs(4'b0000, "S0");

        //compra normal

        E = 1; C = 1; startTick = 1;
        @(negedge clk); // estado cero a uno
        startTick = 0;
        check_outputs(4'b0000, "S1");

        @(negedge clk); // estado uno a tres osea entrega y descuenta Stock
        check_outputs(4'b1011, "S3 osea DS");

        @(negedge clk); // estado tres a cuatro inmediatamente tras 1 ciclo (DS baja a negado)
        check_outputs(4'b1001, "S4 osea DS negado, LE=1 y VD=1");

        @(negedge clk);             // S4
        check_outputs(4'b1001, "mantiene la entrega y vuelto en S4");

        restartTick = 1;
        @(negedge clk); // estado cuatro a reposo osea S0
        restartTick = 0;
        check_outputs(4'b0000, "S0");

        //caso reset asincrono en media operacion
        E = 1; C = 1; startTick = 1;
        @(negedge clk); startTick = 0; // S1
        @(negedge clk);                // S3
        @(negedge clk);                // S4
        #2 reset = 1;                  // Reset antes del flanco de reloj
        #2 check_outputs(4'b0000, "reset asincrono desde S4 -> S0 inmediato");
        reset = 0;

        //corroborar de que este bien hecho
        #10;
        if (errors == 0)
            $display("no hubo errores :D");
        else
            $display("hubo errores :C", errors);
        $finish;
    end

endmodule