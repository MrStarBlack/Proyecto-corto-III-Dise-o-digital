`timescale 1ns/1ps

module SubsistemaAritmetico (
    input  logic       clk,
    input  logic       reset,

    input  logic [1:0] productoRegistrado,
    input  logic [2:0] coinsregistradas,

    input  logic       DS,
    input  logic       restartTick,

    output logic       E,
    output logic       C,

    output logic [5:0] monto,
    output logic [4:0] vuelto,
    output logic [4:0] devolver
);

    // Variables para almacenar los datos de la compra (escala en unidades de 50 colones)
    logic signed [5:0] precio;
    logic signed [5:0] monto_signed;
    logic signed [5:0] diferencia;
    logic              falta;

    // Cantidad disponible de cada producto
    logic [2:0] inv_a, inv_b, inv_c;

    // Precios correspondientes (A=150 -> 3, B=250 -> 5, C=350 -> 7)
    logic signed [5:0] precio_sel;

    always_comb begin
        precio_sel = 6'd0;
        E = 1'b0;

        case (productoRegistrado)
            2'b00: begin
                precio_sel = 6'd3;
                E = (inv_a > 0);
            end

            2'b01: begin
                precio_sel = 6'd5;
                E = (inv_b > 0);
            end

            2'b10: begin
                precio_sel = 6'd7;
                E = (inv_c > 0);
            end

            default: begin
                precio_sel = 6'd0;
                E = 1'b0;
            end
        endcase
    end

    // Cada moneda de 100 equivale a 2 unidades de 50 colones
    assign precio       = precio_sel;
    assign monto_signed = restartTick ? 6'sd0 : {2'b00, coinsregistradas, 1'b0};
    assign diferencia   = monto_signed - precio;

    // Actualizacion secuencial del inventario (se conserva al presionar RESTART)
    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            inv_a <= 3'd5;
            inv_b <= 3'd5;
            inv_c <= 3'd5;
        end
        else if (DS && E) begin
            case (productoRegistrado)
                2'b00: inv_a <= inv_a - 1'b1;
                2'b01: inv_b <= inv_b - 1'b1;
                2'b10: inv_c <= inv_c - 1'b1;
                default: ;
            endcase
        end
    end

    assign falta    = (diferencia < 0);
    assign C        = !falta;

    assign monto    = monto_signed[5:0];
    assign vuelto   = C ? diferencia[4:0] : 5'd0;
    assign devolver = monto_signed[4:0];

endmodule
