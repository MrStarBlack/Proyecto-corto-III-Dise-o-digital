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

    // 3. Conversion Binario a BCD en 2 etapas de 5 bits (cierra timing a 27 MHz)
    logic [15:0] bcd_s1_comb;
    logic [15:0] bcd_s1_reg;
    logic [4:0]  rem_s1_reg;
    integer      i;

    always_comb begin
        bcd_s1_comb = 16'd0;
        for (i = 9; i >= 5; i = i - 1) begin
            if (bcd_s1_comb[3:0]   >= 4'd5) bcd_s1_comb[3:0]   = bcd_s1_comb[3:0]   + 4'd3;
            if (bcd_s1_comb[7:4]   >= 4'd5) bcd_s1_comb[7:4]   = bcd_s1_comb[7:4]   + 4'd3;
            if (bcd_s1_comb[11:8]  >= 4'd5) bcd_s1_comb[11:8]  = bcd_s1_comb[11:8]  + 4'd3;
            if (bcd_s1_comb[15:12] >= 4'd5) bcd_s1_comb[15:12] = bcd_s1_comb[15:12] + 4'd3;
            bcd_s1_comb = {bcd_s1_comb[14:0], cantidad_reg[i]};
        end
    end

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            bcd_s1_reg <= 16'd0;
            rem_s1_reg <= 5'd0;
        end
        else begin
            bcd_s1_reg <= bcd_s1_comb;
            rem_s1_reg <= cantidad_reg[4:0];
        end
    end

    logic [15:0] bcd_s2_comb;
    logic [3:0]  miles;
    logic [3:0]  centenas;
    logic [3:0]  decenas;
    logic [3:0]  unidades;
    integer      j;

    always_comb begin
        bcd_s2_comb = bcd_s1_reg;
        for (j = 4; j >= 0; j = j - 1) begin
            if (bcd_s2_comb[3:0]   >= 4'd5) bcd_s2_comb[3:0]   = bcd_s2_comb[3:0]   + 4'd3;
            if (bcd_s2_comb[7:4]   >= 4'd5) bcd_s2_comb[7:4]   = bcd_s2_comb[7:4]   + 4'd3;
            if (bcd_s2_comb[11:8]  >= 4'd5) bcd_s2_comb[11:8]  = bcd_s2_comb[11:8]  + 4'd3;
            if (bcd_s2_comb[15:12] >= 4'd5) bcd_s2_comb[15:12] = bcd_s2_comb[15:12] + 4'd3;
            bcd_s2_comb = {bcd_s2_comb[14:0], rem_s1_reg[j]};
        end
    end

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            miles    <= 4'd0;
            centenas <= 4'd0;
            decenas  <= 4'd0;
            unidades <= 4'd0;
        end
        else begin
            miles    <= bcd_s2_comb[15:12];
            centenas <= bcd_s2_comb[11:8];
            decenas  <= bcd_s2_comb[7:4];
            unidades <= bcd_s2_comb[3:0];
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
