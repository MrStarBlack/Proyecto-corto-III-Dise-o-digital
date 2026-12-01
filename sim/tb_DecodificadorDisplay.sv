
module tb_DecodificadorDisplay;

    logic clk;
    logic reset;
    logic [9:0] vuelto;
    logic [9:0] devolver;
    logic LR;
    logic VD;

    logic [6:0] seg;
    logic [3:0] dig;

    // Instancia del modulo
    DecodificadorDisplay uut (
        .clk(clk),
        .reset(reset),
        .vuelto(vuelto),
        .devolver(devolver),
        .LR(LR),
        .VD(VD),
        .seg(seg),
        .dig(dig)
    );

    // Reloj
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin

        // Archivo para GTKWave
        $dumpfile("sim/decodificador.vcd");
        $dumpvars(0, tb_DecodificadorDisplay);

        // Valores iniciales
        reset = 1;
        vuelto = 0;
        devolver = 0;
        LR = 0;
        VD = 0;

        $display("Inicio de la simulacion");

        repeat (2) @(negedge clk);
        reset = 0;

        // Mostrar 100 colones
        $display("Prueba 1: Mostrar 100 colones");
        @(negedge clk);
        devolver = 100;
        LR = 1;

        repeat (65536) @(negedge clk);
        LR = 0;

        // Mostrar 200 colones
        $display("Prueba 2: Mostrar 200 colones");
        @(negedge clk);
        devolver = 200;
        LR = 1;

        repeat (65536) @(negedge clk);
        LR = 0;

        // Mostrar 25 colones
        $display("Prueba 3: Mostrar 25 colones");
        @(negedge clk);
        vuelto = 25;
        VD = 1;

        repeat (65536) @(negedge clk);
        VD = 0;

        // Mostrar 150 colones
        $display("Prueba 4: Mostrar 150 colones");
        @(negedge clk);
        vuelto = 150;
        VD = 1;

        repeat (65536) @(negedge clk);
        VD = 0;

        // Mostrar 400 colones
        $display("Prueba 5: Mostrar 400 colones");
        @(negedge clk);
        devolver = 400;
        LR = 1;

        repeat (65536) @(negedge clk);
        LR = 0;

        // Reinicio
        $display("Prueba 6: Reinicio");
        @(negedge clk);
        reset = 1;

        repeat (2) @(negedge clk);
        reset = 0;

        $display("Fin de la simulacion");

        $finish;

    end

endmodule
