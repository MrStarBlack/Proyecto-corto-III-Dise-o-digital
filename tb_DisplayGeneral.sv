
`timescale 1ns/1ps

module tb_DisplayGeneral;

    logic clk;
    logic rst;

    logic [1:0] modo;
    logic [1:0] producto;
    logic [5:0] monto;
    logic [4:0] vuelto;

    logic [6:0] seg;
    logic [3:0] dig;

    integer errores;
    integer i;

    logic [1:0] posicion;
    logic [3:0] numero;
    logic [6:0] seg_esperado;
    logic [3:0] dig_esperado;
    logic blank_esperado;

    DisplayGeneral DUT (
        .clk(clk),
        .rst(rst),
        .modo(modo),
        .producto(producto),
        .monto(monto),
        .vuelto(vuelto),
        .seg(seg),
        .dig(dig)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    function automatic logic [6:0] decodificar(input logic [3:0] n);

        case (n)
            0: decodificar = 7'b0111111;
            1: decodificar = 7'b0000110;
            2: decodificar = 7'b1011011;
            3: decodificar = 7'b1001111;
            4: decodificar = 7'b1100110;
            5: decodificar = 7'b1101101;
            6: decodificar = 7'b1111101;
            7: decodificar = 7'b0000111;
            8: decodificar = 7'b1111111;
            9: decodificar = 7'b1101111;
            default: decodificar = 7'b0000000;
        endcase

    endfunction

    // Prueba los cuatro displays
    task revisar_display;
        begin

            for (i = 0; i < 65536; i = i + 1) begin

                @(negedge clk);

                posicion = DUT.rcnt[15:14] - 2'd1;

                numero = 4'd0;
                blank_esperado = 1'b0;
                case (modo)

                    // Producto
                    2'b00: begin
                        if (posicion == 2'd3)
                            numero = producto + 1'b1;
                        else
                            blank_esperado = 1'b1;
                    end

                    2'b01: begin
                        if (posicion == 2'd2)
                            numero = monto / 10;
                        else if (posicion == 2'd3)
                            numero = monto % 10;
                        else
                            blank_esperado = 1'b1;

                        if (posicion == 2'd2 && numero == 0)
                            blank_esperado = 1'b1;
                    end

                    2'b10: begin
                        if (posicion == 2'd2)
                            numero = vuelto / 10;
                        else if (posicion == 2'd3)
                            numero = vuelto % 10;
                        else
                            blank_esperado = 1'b1;

                        if (posicion == 2'd2 && numero == 0)
                            blank_esperado = 1'b1;
                    end

                    default: begin
                        numero = 4'd0;
                        blank_esperado = 1'b1;
                    end

                endcase

                if (modo == 2'b11)
                    blank_esperado = 1'b1;
                dig_esperado = 4'b0000;

                if (!blank_esperado)
                    dig_esperado = 4'b0001 << posicion;

                seg_esperado = decodificar(numero);

                if (blank_esperado)
                    seg_esperado = 7'b0000000;

                if (dig !== dig_esperado) begin
                    $display("Error en dig: modo=%b, posicion=%b, esperado=%b, obtenido=%b",
                             modo, posicion, dig_esperado, dig);
                    errores = errores + 1;
                end

                // Comprobar los segmentos
                if (seg !== seg_esperado) begin
                    $display("Error en seg: modo=%b, numero=%d, esperado=%b, obtenido=%b",
                             modo, numero, seg_esperado, seg);
                    errores = errores + 1;
                end

            end

        end
    endtask

    // Pruebas
    initial begin

        errores = 0;
        rst = 1;

        modo = 0;
        producto = 0;
        monto = 0;
        vuelto = 0;

        $display(" PRUEBAS DEL DISPLAY GENERAL");

        repeat (2) @(posedge clk);
        #1 rst = 0;

        // Prueba 1: Mostrar producto C
        $display("\nPrueba 1: Producto C");

        producto = 2'b10;
        modo = 2'b00;

        revisar_display();

        // Prueba 2: Mostrar monto 42
        $display("\nPrueba 2: Monto 42");

        monto = 6'd42;
        modo = 2'b01;

        revisar_display();

        // Prueba 3: Mostrar vuelto 17
        $display("\nPrueba 3: Vuelto 17");

        vuelto = 5'd17;
        modo = 2'b10;

        revisar_display();

        // Prueba 4: Apagar displays
        $display("\nPrueba 4: Displays apagados");

        modo = 2'b11;

        revisar_display();

        // Resultado
        if (errores == 0)
            $display("Todas las pruebas fueron correctas");
        else
            $display("Se encontraron %0d errores", errores);

        $finish;

    end

endmodule
