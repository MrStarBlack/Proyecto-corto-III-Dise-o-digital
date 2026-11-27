
module SubsistemaAritmetico (
    input  logic       clk,
    input  logic       rst,

    input  logic [1:0] producto,
    input  logic [3:0] monedas,

    input  logic       ld_precio,
    input  logic       ld_monto,
    input  logic       calc_vuelto,
    input  logic       dec_inv,
    input  logic       clr,

    output logic       hay_stock,
    output logic       falta,
    output logic       cubre,

    output logic [4:0] vuelto,
    output logic [4:0] devolver
);

    // Variables para almacenar los datos de la compra
    logic signed [5:0] precio;
    logic signed [5:0] monto;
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
        hay_stock = 1'b0;

        case (producto)
            2'b00: begin
                precio_sel = 6'd3;
                hay_stock = (inv_a > 0);
            end

            2'b01: begin
                precio_sel = 6'd5;
                hay_stock = (inv_b > 0);
            end

            2'b10: begin
                precio_sel = 6'd7;
                hay_stock = (inv_c > 0);
            end

            default: begin
                precio_sel = 6'd0;
                hay_stock = 1'b0;
            end
        endcase
    end

    // Se suman las monedas al credito que ya se tiene.
    assign suma_ext = {2'b00, monto[4:0]} + {3'b000, monedas};

    assign overflow = (suma_ext > 7'd31);
    always_ff @(posedge clk or posedge rst) begin

        if (rst) begin
            precio     <= 6'd0;
            monto      <= 6'd0;
            diferencia <= 6'd0;

            inv_a <= 3'd5;
            inv_b <= 3'd5;
            inv_c <= 3'd5;
        end

        else if (clr) begin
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

            if (dec_inv && hay_stock) begin
                case (producto)

                    2'b00: inv_a <= inv_a - 1'b1;
                    2'b01: inv_b <= inv_b - 1'b1;
                    2'b10: inv_c <= inv_c - 1'b1;

                    default: ;
                endcase
            end
         end
    end

    assign falta = (diferencia < 0);
    assign cubre = !falta;

    assign vuelto = cubre ? diferencia[4:0] : 5'd0;

    assign devolver = monto[4:0];

endmodule
