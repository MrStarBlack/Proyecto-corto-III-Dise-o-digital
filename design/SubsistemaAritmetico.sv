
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

    // Registros de precio e inventario
    logic [9:0] precio;

    logic [2:0] inv_a;
    logic [2:0] inv_b;
    logic [2:0] inv_c;

    // Senales para calcular el dinero
    logic [9:0] precio_sel;
    logic [2:0] cantidad_monedas;
    logic [9:0] valor_monedas;

    // Seleccion del precio y disponibilidad
    always_comb begin

        precio_sel = 10'd0;
        E = 1'b0;

        case (productoRegistrado)

            2'b00: begin
                precio_sel = 10'd150;
                E = (inv_a > 0);
            end

            2'b01: begin
                precio_sel = 10'd275;
                E = (inv_b > 0);
            end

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

    // Cada interruptor activado representa 100 colones
    always_comb begin

        cantidad_monedas =
            {2'b00, coinsregistradas[0]} +
            {2'b00, coinsregistradas[1]} +
            {2'b00, coinsregistradas[2]} +
            {2'b00, coinsregistradas[3]};

        valor_monedas = cantidad_monedas * 10'd100;

    end

    // Registros de precio, monto e inventario
    always_ff @(posedge clk or posedge reset) begin

        if (reset) begin

            precio <= 10'd0;
            monto  <= 10'd0;

            inv_a <= 3'd3;
            inv_b <= 3'd3;
            inv_c <= 3'd3;

        end

        else if (restartTick) begin

            precio <= 10'd0;
            monto  <= 10'd0;

        end

        else begin

            // Cargar precio del producto seleccionado
            if (ld_precio)
                precio <= precio_sel;

            // Cargar el dinero ingresado
            if (ld_monto)
                monto <= valor_monedas;

            // Descontar inventario solamente cuando
            // la compra fue aceptada
            if (DS && E) begin

                case (productoRegistrado)

                    2'b00:
                        if (inv_a > 0)
                            inv_a <= inv_a - 1'b1;

                    2'b01:
                        if (inv_b > 0)
                            inv_b <= inv_b - 1'b1;

                    2'b10:
                        if (inv_c > 0)
                            inv_c <= inv_c - 1'b1;

                    default: ;

                endcase

            end

        end

    end

    // Comparacion directa del dinero con el precio
    assign falta = (monto < precio);
    assign C     = (monto >= precio);

    // Si alcanza el dinero, calcular el vuelto.
    // Si no alcanza, el vuelto es cero porque se devuelve
    // la totalidad del dinero ingresado.
    assign vuelto = C ? (monto - precio) : 10'd0;

    // Dinero completo que se devuelve cuando no alcanza
    assign devolver = monto;

endmodule
