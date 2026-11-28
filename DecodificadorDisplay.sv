`timescale 1ns/1ps

module DecodificadorDisplay #(
    parameter SEG_ACTIVE_LOW = 0, // 0: segmentos activos en alto (catodo comun)
    parameter DIG_ACTIVE_LOW = 0  // 0: transistores NPN 2N3904 activos con '1' (3.3 V)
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

    // 1. Contador para refrescar los cuatro displays (~412 Hz por digito a 27 MHz)
    logic [15:0] rcnt;

    always_ff @(posedge clk or posedge reset) begin
        if (reset)
            rcnt <= 16'd0;
        else
            rcnt <= rcnt + 1'b1;
    end

    // 2. Registro de entrada del valor a desplegar
    logic [9:0] cantidad_reg;

    always_ff @(posedge clk or posedge reset) begin
        if (reset)
            cantidad_reg <= 10'd0;
        else if (LR)
            cantidad_reg <= devolver;
        else if (VD)
            cantidad_reg <= vuelto;
        else
            cantidad_reg <= 10'd0;
    end

    // 3. Conversion Binario a BCD en 2 etapas registradas (sin divisiones ni lazos for)
    // Etapa 1: calcula miles y centenas
    logic [3:0] miles_comb;
    logic [3:0] centenas_comb;
    logic [9:0] rem_cent_comb;

    always_comb begin
        if (cantidad_reg >= 10'd1000) begin
            miles_comb    = 4'd1;
            rem_cent_comb = cantidad_reg - 10'd1000;
        end
        else begin
            miles_comb    = 4'd0;
            rem_cent_comb = cantidad_reg;
        end

        if      (rem_cent_comb >= 10'd900) begin centenas_comb = 4'd9; rem_cent_comb = rem_cent_comb - 10'd900; end
        else if (rem_cent_comb >= 10'd800) begin centenas_comb = 4'd8; rem_cent_comb = rem_cent_comb - 10'd800; end
        else if (rem_cent_comb >= 10'd700) begin centenas_comb = 4'd7; rem_cent_comb = rem_cent_comb - 10'd700; end
        else if (rem_cent_comb >= 10'd600) begin centenas_comb = 4'd6; rem_cent_comb = rem_cent_comb - 10'd600; end
        else if (rem_cent_comb >= 10'd500) begin centenas_comb = 4'd5; rem_cent_comb = rem_cent_comb - 10'd500; end
        else if (rem_cent_comb >= 10'd400) begin centenas_comb = 4'd4; rem_cent_comb = rem_cent_comb - 10'd400; end
        else if (rem_cent_comb >= 10'd300) begin centenas_comb = 4'd3; rem_cent_comb = rem_cent_comb - 10'd300; end
        else if (rem_cent_comb >= 10'd200) begin centenas_comb = 4'd2; rem_cent_comb = rem_cent_comb - 10'd200; end
        else if (rem_cent_comb >= 10'd100) begin centenas_comb = 4'd1; rem_cent_comb = rem_cent_comb - 10'd100; end
        else                               begin centenas_comb = 4'd0;                                         end
    end

    logic [3:0] miles_s1;
    logic [3:0] centenas_s1;
    logic [6:0] rem_99_s1;

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            miles_s1    <= 4'd0;
            centenas_s1 <= 4'd0;
            rem_99_s1   <= 7'd0;
        end
        else begin
            miles_s1    <= miles_comb;
            centenas_s1 <= centenas_comb;
            rem_99_s1   <= rem_cent_comb[6:0];
        end
    end

    // Etapa 2: calcula decenas y unidades
    logic [3:0] decenas_comb;
    logic [6:0] rem_dec_comb;

    always_comb begin
        if      (rem_99_s1 >= 7'd90) begin decenas_comb = 4'd9; rem_dec_comb = rem_99_s1 - 7'd90; end
        else if (rem_99_s1 >= 7'd80) begin decenas_comb = 4'd8; rem_dec_comb = rem_99_s1 - 7'd80; end
        else if (rem_99_s1 >= 7'd70) begin decenas_comb = 4'd7; rem_dec_comb = rem_99_s1 - 7'd70; end
        else if (rem_99_s1 >= 7'd60) begin decenas_comb = 4'd6; rem_dec_comb = rem_99_s1 - 7'd60; end
        else if (rem_99_s1 >= 7'd50) begin decenas_comb = 4'd5; rem_dec_comb = rem_99_s1 - 7'd50; end
        else if (rem_99_s1 >= 7'd40) begin decenas_comb = 4'd4; rem_dec_comb = rem_99_s1 - 7'd40; end
        else if (rem_99_s1 >= 7'd30) begin decenas_comb = 4'd3; rem_dec_comb = rem_99_s1 - 7'd30; end
        else if (rem_99_s1 >= 7'd20) begin decenas_comb = 4'd2; rem_dec_comb = rem_99_s1 - 7'd20; end
        else if (rem_99_s1 >= 7'd10) begin decenas_comb = 4'd1; rem_dec_comb = rem_99_s1 - 7'd10; end
        else                         begin decenas_comb = 4'd0; rem_dec_comb = rem_99_s1;         end
    end

    logic [3:0] miles;
    logic [3:0] centenas;
    logic [3:0] decenas;
    logic [3:0] unidades;

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            miles    <= 4'd0;
            centenas <= 4'd0;
            decenas  <= 4'd0;
            unidades <= 4'd0;
        end
        else begin
            miles    <= miles_s1;
            centenas <= centenas_s1;
            decenas  <= decenas_comb;
            unidades <= rem_dec_comb[3:0];
        end
    end

    // 4. Seleccion del digito con supresion de ceros a la izquierda
    logic [3:0] digito;
    logic [3:0] dig_raw;
    logic       blank;

    always_comb begin
        dig_raw = 4'b0000;
        digito  = 4'd0;
        blank   = 1'b0;

        case (rcnt[15:14])
            2'b00: begin
                dig_raw = 4'b0001; // Unidades -> dig[0] (pin 32)
                digito  = unidades;
                blank   = 1'b0;
            end

            2'b01: begin
                dig_raw = 4'b0010; // Decenas -> dig[1] (pin 49)
                digito  = decenas;
                blank   = (miles == 4'd0) && (centenas == 4'd0) && (decenas == 4'd0);
            end

            2'b10: begin
                dig_raw = 4'b0100; // Centenas -> dig[2] (pin 31)
                digito  = centenas;
                blank   = (miles == 4'd0) && (centenas == 4'd0);
            end

            2'b11: begin
                dig_raw = 4'b1000; // Miles -> dig[3] (pin 48)
                digito  = miles;
                blank   = (miles == 4'd0);
            end

            default: begin
                dig_raw = 4'b0000;
                digito  = 4'd0;
                blank   = 1'b1;
            end
        endcase

        if (blank)
            dig_raw = 4'b0000;
    end

    // 5. Decodificacion de los segmentos abcdefg (seg[6]=a ... seg[0]=g)
    logic [6:0] seg_raw;

    always_comb begin
        if (blank) begin
            seg_raw = 7'b000_0000;
        end
        else begin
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
    end

    // 6. Salidas registradas con reinicio sincronizado al reset global
    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            seg <= SEG_ACTIVE_LOW ? 7'h7F : 7'h00;
            dig <= DIG_ACTIVE_LOW ? 4'hF  : 4'h0;
        end
        else begin
            seg <= SEG_ACTIVE_LOW ? ~seg_raw : seg_raw;
            dig <= DIG_ACTIVE_LOW ? ~dig_raw : dig_raw;
        end
    end

endmodule
