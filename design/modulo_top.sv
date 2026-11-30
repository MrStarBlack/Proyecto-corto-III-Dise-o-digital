`timescale 1ns/1ps

module modulo_top #(
    parameter N_DEBOUNCE     = 19,
    parameter ACTIVE_LOW_RST = 1,
    parameter ACTIVE_LOW_BTN = 1,
    parameter ACTIVE_LOW_SW  = 0,
    parameter SEG_ACTIVE_LOW = 0, // 0: segmentos activos en alto
    parameter DIG_ACTIVE_LOW = 0 // 0: transistores NPN activos en alto
)(
    input  logic       clk,
    input  logic       reset_global,
    input  logic       start,
    input  logic       restart,

    input  logic [1:0] producto,
    input  logic [3:0] moneda,

    output logic       led_producto_A,
    output logic       led_producto_B,
    output logic       led_producto_C,

    output logic       led_agotado_A,
    output logic       led_agotado_B,
    output logic       led_agotado_C,

    output logic       led_retorno,
    output logic       led_vuelto,

    output logic [6:0] seg,
    output logic [3:0] dig
);

    logic reset_int;
    logic start_in;
    logic restart_in;
    logic [1:0] producto_in;
    logic [3:0] moneda_in;

    logic startTick;
    logic restartTick;

    logic [1:0] productoRegistrado;
    logic [3:0] coinsregistradas;
    logic E, C, falta;
    logic LE, LR, DS, VD;

    logic [9:0] monto;
    logic [9:0] vuelto;
    logic [9:0] devolver;

    logic       transaction_active;
    logic       start_accept;
    logic       restart_accept;
    logic [2:0] start_pipe;

    // Polaridad de entradas fisicas
    assign reset_int   = ACTIVE_LOW_RST ? ~reset_global : reset_global;
    assign start_in    = ACTIVE_LOW_BTN ? ~start        : start;
    assign restart_in  = ACTIVE_LOW_BTN ? ~restart      : restart;
    assign producto_in = ACTIVE_LOW_SW  ? ~producto     : producto;
    assign moneda_in   = ACTIVE_LOW_SW  ? ~moneda       : moneda;

    // Debouncer START
    Debounce #(
        .N(N_DEBOUNCE)
    ) u_debounce_start (
        .clk     (clk),
        .reset   (reset_int),
        .sw      (start_in),
        .db_level(),
        .db_tick (startTick)
    );

    // Debouncer RESTART
    Debounce #(
        .N(N_DEBOUNCE)
    ) u_debounce_restart (
        .clk     (clk),
        .reset   (reset_int),
        .sw      (restart_in),
        .db_level(),
        .db_tick (restartTick)
    );

    // Registros de captura de transaccion
    assign start_accept   = startTick & ~transaction_active;
    assign restart_accept = restartTick & (LR | (VD & ~DS));

    always_ff @(posedge clk or posedge reset_int) begin
        if (reset_int) begin
            transaction_active <= 1'b0;
            productoRegistrado <= 2'b00;
            coinsregistradas   <= 4'b0000;
        end
        else begin
            if (start_accept) begin
                productoRegistrado <= producto_in;
                coinsregistradas   <= moneda_in;
                transaction_active <= 1'b1;
            end
            else if (restart_accept) begin
                transaction_active <= 1'b0;
            end
        end
    end

    // Secuencia de carga aritmetica (3 ciclos: cargar -> restar -> activar FSM)
    always_ff @(posedge clk or posedge reset_int) begin
        if (reset_int)
            start_pipe <= 3'b000;
        else
            start_pipe <= {start_pipe[1:0], start_accept};
    end

    // Subsistema Aritmetico
    SubsistemaAritmetico u_aritmetico (
        .clk               (clk),
        .reset             (reset_int),
        .productoRegistrado(productoRegistrado),
        .coinsregistradas  (coinsregistradas),
        .ld_precio         (start_pipe[0]),
        .ld_monto          (start_pipe[0]),
        .calc_vuelto       (start_pipe[1]),
        .DS                (DS),
        .restartTick       (restart_accept),
        .E                 (E),
        .falta             (falta),
        .C                 (C),
        .monto             (monto),
        .vuelto            (vuelto),
        .devolver          (devolver)
    );

    // Subsistema de Control
    SubsistemaControl u_control (
        .clk        (clk),
        .reset      (reset_int),
        .E          (E),
        .C          (C),
        .startTick  (start_pipe[2]),
        .restartTick(restart_accept),
        .LE         (LE),
        .LR         (LR),
        .DS         (DS),
        .VD         (VD)
    );

    // Subsistema de Despliegue en Display
    DecodificadorDisplay #(
        .SEG_ACTIVE_LOW(SEG_ACTIVE_LOW),
        .DIG_ACTIVE_LOW(DIG_ACTIVE_LOW)
    ) u_display (
        .clk     (clk),
        .reset   (reset_int),
        .vuelto  (vuelto),
        .devolver(devolver),
        .LR      (LR),
        .VD      (VD),
        .seg     (seg),
        .dig     (dig)
    );

    // Salidas de LEDs registradas
    always_ff @(posedge clk or posedge reset_int) begin
        if (reset_int) begin
            led_producto_A <= 1'b0;
            led_producto_B <= 1'b0;
            led_producto_C <= 1'b0;
            led_agotado_A  <= 1'b0;
            led_agotado_B  <= 1'b0;
            led_agotado_C  <= 1'b0;
            led_retorno    <= 1'b0;
            led_vuelto     <= 1'b0;
        end
        else begin
            led_producto_A <= LE && (productoRegistrado == 2'b00);
            led_producto_B <= LE && (productoRegistrado == 2'b01);
            led_producto_C <= LE && (productoRegistrado == 2'b10);

            led_agotado_A  <= LR && !E && (productoRegistrado == 2'b00);
            led_agotado_B  <= LR && !E && (productoRegistrado == 2'b01);
            led_agotado_C  <= LR && !E && (productoRegistrado == 2'b10);

            led_retorno    <= LR;
            led_vuelto     <= VD && (vuelto > 10'd0);
        end
    end

endmodule