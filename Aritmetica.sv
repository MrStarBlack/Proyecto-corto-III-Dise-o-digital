
`timescale 1ns/1ps

module SubsistemaAritmetico (

    input  logic       clk,
    input  logic       reset,

    input  logic [1:0] productoRegistrado,
    input  logic [3:0] coinsregistradas,

    input  logic       ld_precio,
    input  logic       ld_monto,
    input  logic       calc_vuelto,
    input  logic       DS,
    input  logic       restartTick,

    output logic       E,
    output logic       falta,
    output logic       C,

    output logic [9:0] monto,
    output logic [9:0] vuelto,
    output logic [9:0] devolver
);

    // =========================================
    // 1. REGISTROS ARITMETICOS
    // =========================================

    logic [9:0] precio;
    logic signed [10:0] diferencia;

    logic [2:0] inv_a, inv_b, inv_c;

    logic [9:0] precio_sel;
    logic [9:0] suma_monto;

    logic [2:0] cantidad_monedas;
    logic [9:0] valor_monedas;

    // =========================================
    // 2. SELECCION DE PRECIO E INVENTARIO
    // =========================================

    always_comb begin

        precio_sel = 10'd0;
        E = 1'b0;

        case (productoRegistrado)

            // PRODUCTO A = 150 COLONES
            2'b00: begin
                precio_sel = 10'd150;
                E = (inv_a > 0);
            end

            // PRODUCTO B = 200 COLONES
            2'b01: begin
                precio_sel = 10'd200;
                E = (inv_b > 0);
            end

            // PRODUCTO C= 400 COLONES
            2'b10: begin
                precio_sel = 10'd400;
                E = (inv_c > 0);
            end

            default: begin
                precio_sel = 10'd0;
                E = 1'b0;
            end

        endcase

    end

    // =========================================
    // 3. CONTAR SWITCHES ACTIVADOS
    // CADA SWITCH REPRESENTA 100 COLONES
    // =========================================

    always_comb begin

        cantidad_monedas =
            {2'b00, coinsregistradas[0]} +
            {2'b00, coinsregistradas[1]} +
            {2'b00, coinsregistradas[2]} +
            {2'b00, coinsregistradas[3]};

        valor_monedas = cantidad_monedas * 10'd100;

    end

    // =========================================
    // 4. SUMA DEL CREDITO
    // =========================================

    assign suma_monto = monto + valor_monedas;

    // =========================================
    // 5. REGISTROS ARITMETICOS E INVENTARIO
    // =========================================

    always_ff @(posedge clk or posedge reset) begin

        if (reset) begin

            precio     <= 10'd0;
            monto      <= 10'd0;
            diferencia <= 11'sd0;

            // INVENTARIO INICIAL
            inv_a <= 3'd3;
            inv_b <= 3'd3;
            inv_c <= 3'd3;

        end

        else if (restartTick) begin

            precio     <= 10'd0;
            monto      <= 10'd0;
            diferencia <= 11'sd0;

            // CONSERVAR INVENTARIO

        end

        else begin

            // CARGAR PRECIO
            if (ld_precio)
                precio <= precio_sel;

            // CARGAR CREDITO
            if (ld_monto)
                monto <= suma_monto;

            // CALCULAR VUELTO
            if (calc_vuelto) begin

                diferencia <=
                    $signed({1'b0, monto}) -
                    $signed({1'b0, precio});

            end

            // DESCONTAR INVENTARIO
            if (DS && E) begin

                case (productoRegistrado)

                    2'b00:
                        inv_a <= inv_a - 3'd1;

                    2'b01:
                        inv_b <= inv_b - 3'd1;

                    2'b10:
                        inv_c <= inv_c - 3'd1;

                    default: ;

                endcase

            end

        end

    end

    // =========================================
    // 6. SALIDAS ARITMETICAS
    // =========================================

    assign falta = diferencia[10];

    assign C = !falta;

    // Si no alcanza el credito, el vuelto es cero
    assign vuelto =
        falta ? 10'd0 : diferencia[9:0];

    // Dinero total ingresado para devolucion
    assign devolver = monto;

endmodule
