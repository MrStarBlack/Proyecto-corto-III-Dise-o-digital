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

    // Registros aritmeticos
    logic [9:0]         precio;
    logic signed [10:0] diferencia;

    // Registros de inventario
    logic [2:0] inv_a, inv_b, inv_c;

    // Senales combinacionales
    logic [9:0]  precio_sel;
    logic [10:0] suma_ext;
    logic [2:0]  cantidad_monedas;
    logic [9:0]  valor_monedas;

    // Precio e inventario
    always_comb begin
        precio_sel = 10'd0;
        E          = 1'b0;

        case (productoRegistrado)
            2'b00: begin
                precio_sel = 10'd150;
                E          = (inv_a > 3'd0);
            end

            2'b01: begin
                precio_sel = 10'd275;
                E          = (inv_b > 3'd0);
            end

            2'b10: begin
                precio_sel = 10'd400;
                E          = (inv_c > 3'd0);
            end

            default: begin
                precio_sel = 10'd0;
                E          = 1'b0;
            end
        endcase
    end

    // Switches del dinero (cada switch activo equivale a 100 colones)
    always_comb begin
        cantidad_monedas = {2'b00, coinsregistradas[0]} +
                           {2'b00, coinsregistradas[1]} +
                           {2'b00, coinsregistradas[2]} +
                           {2'b00, coinsregistradas[3]};

        valor_monedas    = {7'd0, cantidad_monedas} * 10'd100;
    end

    // Suma extendida a 11 bits para evitar desbordamiento
    assign suma_ext = {1'b0, monto} + {1'b0, valor_monedas};

    // Registros de la aritmetica y el inventario
    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            precio     <= 10'd0;
            monto      <= 10'd0;
            diferencia <= 11'sd0;

            // Stock inicial del inventario
            inv_a      <= 3'd3;
            inv_b      <= 3'd3;
            inv_c      <= 3'd3;
        end
        else if (restartTick) begin
            precio     <= 10'd0;
            monto      <= 10'd0;
            diferencia <= 11'sd0;
        end
        else begin
            // Carga del precio
            if (ld_precio)
                precio <= precio_sel;

            // Carga del credito (protegido contra desbordamiento de 10 bits)
            if (ld_monto && !suma_ext[10])
                monto <= suma_ext[9:0];

            // Calcular vuelto en complemento a 2
            if (calc_vuelto) begin
                diferencia <= $signed({1'b0, monto}) -
                              $signed({1'b0, precio});
            end

            // Disminucion del stock
            if (DS && E) begin
                case (productoRegistrado)
                    2'b00:   inv_a <= inv_a - 3'd1;
                    2'b01:   inv_b <= inv_b - 3'd1;
                    2'b10:   inv_c <= inv_c - 3'd1;
                    default: ;
                endcase
            end
        end
    end

    // Salidas aritmeticas (sin comparadores: se usa el bit de signo de la resta)
    assign falta    = diferencia[10];
    assign C        = !falta;
    assign vuelto   = falta ? 10'd0 : diferencia[9:0];
    assign devolver = monto;

endmodule
