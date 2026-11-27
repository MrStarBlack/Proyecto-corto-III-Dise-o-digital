
`timescale 1ns/1ps

module modulotop#(
    parameter N_DEBOUNCE = 19,
    parameter SEG_ACTIVE_LOW = 0,
    parameter DIG_ACTIVE_LOW = 0
)(
    input  logic       clk,
    input  logic       reset,

    // Entradas del usuario
    input  logic [1:0] PROD_SEL,
    input  logic [2:0] IN_COINS,
    input  logic       start,
    input  logic       restart,

    // LEDs
    output logic       led_entrega,
    output logic       led_agotado,
    output logic       led_vuelto,
    output logic [2:0] led_prod,

    // Display de 7 segmentos
    output logic [6:0] seg,
    output logic [3:0] dig
);

    // =================================================
    // 1. SEÑALES INTERNAS
    // =================================================

    logic startTick, restartTick;

    logic [1:0] productoLectura;
    logic [2:0] coinsLectura;

    logic [1:0] productoRegistrado;
    logic [2:0] coinsregistradas;

    logic E, C, falta;
    logic LE, LR, DS, VD;

    logic signed [5:0] monto;
    logic [4:0] vuelto, devolver;

    logic ld_precio, ld_monto, calc_vuelto;
    logic startTick_ctrl;

    logic transaction_active;
    logic start_accept;
    logic restart_accept;

    logic [1:0] start_pipe;

    // =================================================
    // 2. LECTURA Y ANTIRREBOTE
    // =================================================

    LecturaHexadecimal #(
        .N(N_DEBOUNCE)
    ) u_lectura (
        .clk(clk),
        .reset(reset),

        .PROD_SEL(PROD_SEL),
        .IN_COINS(IN_COINS),

        .start(start),
        .restart(restart),

        .productoRegistrado(productoLectura),
        .coinsregistradas(coinsLectura),

        .startTick(startTick),
        .restartTick(restartTick)
    );

    // =================================================
    // 3. CONTROL DE TRANSACCIONES
    // =================================================

    // Una compra permanece activa hasta recibir
    // un RESTART valido.

    assign start_accept = startTick & ~transaction_active;

    // RESTART solamente se acepta en:
    // S2: devolucion del dinero.
    // S4: finalizacion de una venta exitosa.
    //
    // DS identifica S3, por lo que se evita aceptar
    // RESTART durante el ciclo de entrega.

    assign restart_accept =
        restartTick & (LR | (VD & ~DS));

    always_ff @(posedge clk or posedge reset) begin

        if (reset) begin
            transaction_active <= 1'b0;

            productoRegistrado <= 2'b00;
            coinsregistradas   <= 3'b000;
        end

        else begin

            if (start_accept) begin

                productoRegistrado <= PROD_SEL;
                coinsregistradas   <= IN_COINS;

                transaction_active <= 1'b1;

            end

            if (restart_accept) begin
                transaction_active <= 1'b0;
            end

        end
    end

    // =================================================
    // 4. SECUENCIA DE CARGA ARITMETICA
    // =================================================

    // Etapa 1: cargar precio y monto.
    // Etapa 2: calcular diferencia y habilitar FSM.

    always_ff @(posedge clk or posedge reset) begin

        if (reset)
            start_pipe <= 2'b00;

        else
            start_pipe <= {start_pipe[0], start_accept};

    end

    assign ld_precio      = start_pipe[0];
    assign ld_monto       = start_pipe[0];

    assign calc_vuelto    = start_pipe[1];
    assign startTick_ctrl = start_pipe[1];

    // =================================================
    // 5. SUBSISTEMA ARITMETICO
    // =================================================

    SubsistemaAritmetico u_aritmetico (

        .clk(clk),
        .reset(reset),

        .productoRegistrado(productoRegistrado),
        .coinsregistradas(coinsregistradas),

        .ld_precio(ld_precio),
        .ld_monto(ld_monto),
        .calc_vuelto(calc_vuelto),

        .DS(DS),
        .restartTick(restart_accept),

        .E(E),
        .falta(falta),
        .C(C),

        .monto(monto),
        .vuelto(vuelto),
        .devolver(devolver)

    );

    // =================================================
    // 6. SUBSISTEMA DE CONTROL
    // =================================================

    SubsistemaControl u_control (

        .clk(clk),
        .reset(reset),

        .E(E),
        .C(C),

        .startTick(startTick_ctrl),
        .restartTick(restart_accept),

        .LE(LE),
        .LR(LR),
        .DS(DS),
        .VD(VD)

    );

    // =================================================
    // 7. CONTROL DEL DISPLAY
    // =================================================

    logic [1:0] modo;
    logic [4:0] valor_display;

    // LR: mostrar dinero devuelto.
    // VD: mostrar vuelto de una venta exitosa.
    // Reposo: display apagado.

    assign modo = (LR | VD) ? 2'b10 : 2'b11;

    assign valor_display = LR ? devolver : vuelto;

    DecodificadorDisplay #(
        .SEG_ACTIVE_LOW(SEG_ACTIVE_LOW),
        .DIG_ACTIVE_LOW(DIG_ACTIVE_LOW)
    ) u_display (

        .clk(clk),
        .reset(reset),

        .modo(modo),
        .productoRegistrado(productoRegistrado),

        .monto(monto),
        .vuelto(valor_display),

        .seg(seg),
        .dig(dig)

    );

    // =================================================
    // 8. LEDS
    // =================================================

    assign led_entrega = LE;
    assign led_agotado = LR;
    assign led_vuelto  = VD;

    always_comb begin

        led_prod = 3'b000;

        if (LE) begin

            case (productoRegistrado)

                2'b00: led_prod = 3'b001;
                2'b01: led_prod = 3'b010;
                2'b10: led_prod = 3'b100;

                default: led_prod = 3'b000;

            endcase

        end

    end

endmodule
