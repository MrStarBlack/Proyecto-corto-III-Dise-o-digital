`timescale 1ns/1ps

module DecodificadorDisplay #(
    parameter SEG_ACTIVE_LOW = 1,
    parameter DIG_ACTIVE_LOW = 1
)(
    input  logic       clk,
    input  logic       reset,
    input  logic [9:0] vuelto,
    input  logic [9:0] devolver,
    input  logic       LR,
    input  logic       VD,

    output logic [6:0] seg,
    output logic [3:0] dig
);

    // Contador para refrescar los cuatro displays
    logic [15:0] rcnt;

    always_ff @(posedge clk or posedge reset) begin
        if (reset)
            rcnt <= 16'd0;
        else
            rcnt <= rcnt + 1'b1;
    end

    // Seleccion del dinero que se mostrara
    logic [9:0] cantidad;

    always_comb begin
        if (LR)
            cantidad = devolver;
        else if (VD)
            cantidad = vuelto;
        else
            cantidad = 10'd0;
    end

    // Conversion de binario a decimal
    logic [9:0] miles_full, centenas_full, decenas_full, unidades_full;
    logic [3:0] miles;
    logic [3:0] centenas;
    logic [3:0] decenas;
    logic [3:0] unidades;

    always_comb begin
        miles_full    = cantidad / 10'd1000;
        centenas_full = (cantidad % 10'd1000) / 10'd100;
        decenas_full  = (cantidad % 10'd100) / 10'd10;
        unidades_full = cantidad % 10'd10;

        miles         = miles_full[3:0];
        centenas      = centenas_full[3:0];
        decenas       = decenas_full[3:0];
        unidades      = unidades_full[3:0];
    end

    // Seleccion del digito (dig[3]=miles ... dig[0]=unidades)
    logic [3:0] digito;
    logic [3:0] dig_raw;

    always_comb begin
        dig_raw = 4'b0000;
        digito  = 4'd0;

        case (rcnt[15:14])
            2'b00: begin
                dig_raw = 4'b0001;
                digito  = unidades;
            end

            2'b01: begin
                dig_raw = 4'b0010;
                digito  = decenas;
            end

            2'b10: begin
                dig_raw = 4'b0100;
                digito  = centenas;
            end

            2'b11: begin
                dig_raw = 4'b1000;
                digito  = miles;
            end

            default: begin
                dig_raw = 4'b0000;
                digito  = 4'd0;
            end
        endcase
    end

    // Decodificacion de los segmentos abcdefg (seg[6]=a ... seg[0]=g)
    logic [6:0] seg_raw;

    always_comb begin
        case (digito)
            //                abc_defg
            4'd0:    seg_raw = 7'b111_1110;
            4'd1:    seg_raw = 7'b011_0000;
            4'd2:    seg_raw = 7'b110_1101;
            4'd3:    seg_raw = 7'b111_1001;
            4'd4:    seg_raw = 7'b011_0011;
            4'd5:    seg_raw = 7'b101_1011;
            4'd6:    seg_raw = 7'b101_1111;
            4'd7:    seg_raw = 7'b111_0000;
            4'd8:    seg_raw = 7'b111_1111;
            4'd9:    seg_raw = 7'b111_0011;
            default: seg_raw = 7'b000_0000;
        endcase
    end

    // Adaptacion a la polaridad fisica de los segmentos
    assign seg = SEG_ACTIVE_LOW ? ~seg_raw : seg_raw;

    // Adaptacion a la polaridad fisica de los displays
    assign dig = DIG_ACTIVE_LOW ? ~dig_raw : dig_raw;

endmodule
