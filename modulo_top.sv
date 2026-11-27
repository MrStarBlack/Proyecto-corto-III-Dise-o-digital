`timescale 1ns/1ps

module TopMaquinaExpendedora #(
    parameter N_DEBOUNCE   = 19,   // antirrebote a 27 MHz
    parameter SEG_ACTIVE_LOW = 0,
    parameter DIG_ACTIVE_LOW = 0
)(
    input  logic       clk,          // 27 MHz
    input  logic       reset,

    // Entradas del usuario
    input  logic [1:0] PROD_SEL,     // producto: 00=A, 01=B, 10=C
    input  logic [2:0] IN_COINS,     // cantidad de monedas (dip-switch)
    input  logic       start,
    input  logic       restart,

    // LEDs
    output logic       led_entrega,  // LE
    output logic       led_agotado,  // LR
    output logic       led_vuelto,   // VD
    output logic [2:0] led_prod,     // LED del producto entregado (A, B, C)

    // Display de 7 segmentos
    output logic [6:0] seg,
    output logic [3:0] dig
);
    // Señales internas
    logic [1:0] productoRegistrado;
    logic [2:0] coinsregistradas;
    logic       startTick, restartTick;

    logic       E, C, falta;
    logic       LE, LR, DS, VD;

    logic signed [5:0] monto;
    logic [4:0]        vuelto, devolver;

    logic       ld_precio, ld_monto, calc_vuelto;
    logic       startTick_ctrl;

    // 1. Lectura de producto y monedas (con antirrebote)

    LecturaHexadecimal #(N_DEBOUNCE) u_lectura (
        .clk               (clk),
        .reset             (reset),
        .PROD_SEL          (PROD_SEL),
        .IN_COINS          (IN_COINS),
        .start             (start),
        .restart           (restart),
        .productoRegistrado(productoRegistrado),
        .coinsregistradas  (coinsregistradas),
        .startTick         (startTick),
        .restartTick       (restartTick)
    );

    // Secuencia de las señales de carga del subsistema aritmetico y se ignora un nuevo start mientras la venta está en curso

    logic       busy, start_ok;
    logic [1:0] start_pipe;

    assign busy     = LE | LR;
    assign start_ok = startTick & ~busy;

    always_ff @(posedge clk or posedge reset) begin
        if (reset) start_pipe <= 2'b00;
        else       start_pipe <= {start_pipe[0], start_ok};
    end

    assign ld_precio      = start_pipe[0];  
    assign ld_monto       = start_pipe[0];  
    assign calc_vuelto    = start_pipe[1];  
    assign startTick_ctrl = start_pipe[1];  

    // Subsistema aritmético (credito, precio, vuelto, inventario)

    SubsistemaAritmetico u_aritmetico (
        .clk               (clk),
        .reset             (reset),
        .productoRegistrado(productoRegistrado),
        .coinsregistradas  (coinsregistradas),
        .ld_precio         (ld_precio),
        .ld_monto          (ld_monto),
        .calc_vuelto       (calc_vuelto),
        .DS                (DS),
        .restartTick       (restartTick),
        .E                 (E),
        .falta             (falta),
        .C                 (C),
        .monto             (monto),
        .vuelto            (vuelto),
        .devolver          (devolver)
    );

    // Subsistema de control

    SubsistemaControl u_control (
        .clk        (clk),
        .reset      (reset),
        .E          (E),
        .C          (C),
        .startTick  (startTick_ctrl),
        .restartTick(restartTick),
        .LE         (LE),
        .LR         (LR),
        .DS         (DS),
        .VD         (VD)
    );

    // Despliegue
    //    - S2 (LR): se devuelve todo el dinero ingresado
    //    - S3/S4 (VD): se muestra el vuelto
    //    - Reposo: display apagado

    logic [1:0] modo;
    logic [4:0] valor_display;

    assign modo          = (LR | VD) ? 2'b10 : 2'b11;
    assign valor_display = LR ? devolver : vuelto;

    DecodificadorDisplay #(
        .SEG_ACTIVE_LOW(SEG_ACTIVE_LOW),
        .DIG_ACTIVE_LOW(DIG_ACTIVE_LOW)
    ) u_display (
        .clk               (clk),
        .reset             (reset),
        .modo              (modo),
        .productoRegistrado(productoRegistrado),
        .monto             (monto),
        .vuelto            (valor_display),
        .seg               (seg),
        .dig               (dig)
    );

    // los leds

    assign led_entrega = LE;
    assign led_agotado = LR;
    assign led_vuelto  = VD;

    always_comb begin
        led_prod = 3'b000;
        if (LE) begin
            case (productoRegistrado)
                2'b00:   led_prod = 3'b001;
                2'b01:   led_prod = 3'b010;
                2'b10:   led_prod = 3'b100;
                default: led_prod = 3'b000;
            endcase
        end
    end

endmodule
