
`timescale 1ns/1ps

module tb_SubsistemaAritmetico;

    logic clk;
    logic rst;

    logic [1:0] producto;
    logic [3:0] monedas;

    logic ld_precio;
    logic ld_monto;
    logic calc_vuelto;
    logic dec_inv;
    logic clr;

    logic hay_stock;
    logic falta;
    logic cubre;

    logic [4:0] vuelto;
    logic [4:0] devolver;

    integer errores;
    integer i;

    // Modulo que se va a probar
    SubsistemaAritmetico DUT (
        .clk(clk),
        .rst(rst),
        .producto(producto),
        .monedas(monedas),
        .ld_precio(ld_precio),
        .ld_monto(ld_monto),
        .calc_vuelto(calc_vuelto),
        .dec_inv(dec_inv),
        .clr(clr),
        .hay_stock(hay_stock),
        .falta(falta),
        .cubre(cubre),
        .vuelto(vuelto),
        .devolver(devolver)
    );

    // Reloj de simulacion: periodo de 10 ns
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Espera a que se actualicen los registros
    task avanzar;
        begin
            @(posedge clk);
            #1;
        end
    endtask

    // Comprueba que los resultados coincidan
    task verificar(
        input logic condicion,
        input string mensaje
    );
        begin
            if (condicion) begin
                $display("[CORRECTO] %s", mensaje);
            end
            else begin
                $display("[ERROR] %s", mensaje);
                errores = errores + 1;
            end
        end
    endtask

    initial begin

        errores = 0;

        rst = 1'b1;

        producto = 2'b00;
        monedas = 4'd0;

        ld_precio = 1'b0;
        ld_monto = 1'b0;
        calc_vuelto = 1'b0;
        dec_inv = 1'b0;
        clr = 1'b0;

        $display("------------------------------------------");
        $display(" TESTBENCH SUBSISTEMA ARITMETICO");
        $display("------------------------------------------");

        // PRUEBA 1: Reinicio del sistema
        repeat (2) avanzar();

        rst = 1'b0;
        avanzar();

        verificar(DUT.inv_a == 5, "Inventario inicial producto A");
        verificar(DUT.inv_b == 5, "Inventario inicial producto B");
        verificar(DUT.inv_c == 5, "Inventario inicial producto C");

        // PRUEBA 2: Seleccion del producto A
        $display("\nPRUEBA 2: Seleccion del producto A");

        producto = 2'b00;
        ld_precio = 1'b1;

        avanzar();

        ld_precio = 1'b0;

        verificar(DUT.precio == 3, "Precio del producto A = 3");
        verificar(hay_stock == 1'b1, "Producto A disponible");

        // PRUEBA 3: Ingreso de monedas
        $display("\nPRUEBA 3: Ingreso de monedas");

        monedas = 4'd5;
        ld_monto = 1'b1;

        avanzar();

        ld_monto = 1'b0;

        verificar(devolver == 5, "Monto acumulado = 5");

        // PRUEBA 4: Calculo del vuelto
        $display("\nPRUEBA 4: Credito suficiente");

        calc_vuelto = 1'b1;
        avanzar();
        calc_vuelto = 1'b0;

        verificar(falta == 1'b0, "No falta dinero");
        verificar(cubre == 1'b1, "El credito cubre el precio");
        verificar(vuelto == 2, "Vuelto esperado = 2");

        // PRUEBA 5: Credito insuficiente
        $display("\nPRUEBA 5: Credito insuficiente");

        clr = 1'b1;
        avanzar();
        clr = 1'b0;

        producto = 2'b01;
        ld_precio = 1'b1;
        avanzar();
        ld_precio = 1'b0;

        monedas = 4'd3;
        ld_monto = 1'b1;
        avanzar();
        ld_monto = 1'b0;

        calc_vuelto = 1'b1;
        avanzar();
        calc_vuelto = 1'b0;

        verificar(falta == 1'b1, "Se detecta que falta dinero");
        verificar(cubre == 1'b0, "El credito no cubre el precio");
        verificar(devolver == 3, "Monto ingresado = 3");
        verificar(vuelto == 0, "No se entrega vuelto");

        // PRUEBA 6: Pago exacto
        $display("\nPRUEBA 6: Pago exacto");

        clr = 1'b1;
        avanzar();
        clr = 1'b0;

        producto = 2'b00;
        ld_precio = 1'b1;
        avanzar();
        ld_precio = 1'b0;

        monedas = 4'd3;
        ld_monto = 1'b1;
        avanzar();
        ld_monto = 1'b0;

        calc_vuelto = 1'b1;
        avanzar();
        calc_vuelto = 1'b0;

        verificar(falta == 1'b0, "El pago es suficiente");
        verificar(vuelto == 0, "Pago exacto, vuelto = 0");

        // PRUEBA 7: Comprobacion de desbordamiento
        $display("\nPRUEBA 7: Desbordamiento");

        clr = 1'b1;
        avanzar();
        clr = 1'b0;

        monedas = 4'd20;
        ld_monto = 1'b1;
        avanzar();

        verificar(devolver == 20, "Primer ingreso de 20");

        monedas = 4'd15;
        avanzar();

        ld_monto = 1'b0;

        verificar(devolver == 20, "Se rechaza la suma que supera 31");

        // PRUEBA 8: Descuento de inventario
        $display("\nPRUEBA 8: Descuento de inventario");

        producto = 2'b00;
        dec_inv = 1'b1;

        avanzar();

        dec_inv = 1'b0;

        verificar(DUT.inv_a == 4, "Inventario A disminuye de 5 a 4");

        // PRUEBA 9: Agotar el inventario
        $display("\nPRUEBA 9: Agotar inventario A");

        for (i = 0; i < 4; i = i + 1) begin
            dec_inv = 1'b1;
            avanzar();
        end

        dec_inv = 1'b0;
        #1;

        verificar(DUT.inv_a == 0, "Inventario A llega a cero");
        verificar(hay_stock == 1'b0, "No hay unidades disponibles");

        // PRUEBA 10: Comprobar que clr no borra el inventario
        $display("\nPRUEBA 10: Limpieza de credito");

        clr = 1'b1;
        avanzar();
        clr = 1'b0;

        verificar(DUT.inv_a == 0, "El inventario se conserva");
        verificar(devolver == 0, "El monto se reinicia");

        // Resultado final

        if (errores == 0)
            $display("Todas las pruebas se realizaron correctamente");
        else
            $display("Se encontraron %0d errores", errores);

        $finish;

    end

endmodule
