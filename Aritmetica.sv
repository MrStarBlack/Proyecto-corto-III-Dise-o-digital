module SubsistemaAritmetico (
    input  logic       clk,
    input  logic       reset,

    input  logic [1:0] productoRegistrado,
    input  logic [2:0] coinsregistradas,

    input  logic       ld_precio,
    input  logic       ld_monto,
    input  logic       calc_vuelto,
    input  logic       DS,
    input  logic       restartTick,

    output logic       E,
    output logic       falta,
    output logic       C,

    output logic signed [5:0] monto,
    output logic [4:0] vuelto,
    output logic [4:0] devolver
);

    // Variables para almacenar los datos de la compra
    logic signed [5:0] precio;
    logic signed [5:0] diferencia;

    // Cantidad disponible de cada producto
    logic [2:0] inv_a, inv_b, inv_c;

    // Precios correspondientes
    logic signed [5:0] precio_sel;

    // Variables utilizadas para acumular las monedas
    logic [6:0] suma_ext;
    logic overflow;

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

    // Se suman las monedas al credito que ya se tiene.
    assign suma_ext = {2'b00, monto[4:0]} + {4'b0000, coinsregistradas};

    assign overflow = (suma_ext > 7'd31);
    always_ff @(posedge clk or posedge reset) begin

        if (reset) begin
            precio     <= 6'd0;
            monto      <= 6'd0;
            diferencia <= 6'd0;

            inv_a <= 3'd5;
            inv_b <= 3'd5;
            inv_c <= 3'd5;
        end

        else if (restartTick) begin
            precio     <= 6'd0;
            monto      <= 6'd0;
            diferencia <= 6'd0;
        end

        else begin

            if (ld_precio)
                precio <= precio_sel;

            if (ld_monto && !overflow)
                monto <= suma_ext[5:0];

            if (calc_vuelto)
                diferencia <= monto - precio;

            if (DS && E) begin
                case (productoRegistrado)

                    2'b00: inv_a <= inv_a - 1'b1;
                    2'b01: inv_b <= inv_b - 1'b1;
                    2'b10: inv_c <= inv_c - 1'b1;

                    default: ;
                endcase
            end
         end
    end

    assign falta = (diferencia < 0);
    assign C = !falta;

    assign vuelto = C ? diferencia[4:0] : 5'd0;

    assign devolver = monto[4:0];

endmodule
