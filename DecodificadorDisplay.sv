module DecodificadorDisplay #(
    parameter SEG_ACTIVE_LOW = 1,
    parameter DIG_ACTIVE_LOW = 1
)(
    input  logic       clk,
    input  logic       reset,
    input  logic [9:0] vuelto,
    input  logic [9:0] devolver,
    input  logic       falta,

    output logic [6:0] seg,
    output logic [3:0] dig
);

    // Contador de refresco utilizado en el anterior proyecto 
    // También se obtuvo de la presentación Useful Circuits, página 26)

    logic [15:0] rcnt;

    always_ff @(posedge clk or posedge reset)
        if (reset)
            rcnt <= 16'd0;
        else
            rcnt <= rcnt + 1'b1;

    // 2. SELECCION DEL DINERO A MOSTRAR
    logic [9:0] cantidad;

        always_comb begin

            if (falta)
                cantidad = devolver;

        else
                cantidad = vuelto;

    end

    // 3. CONVERSION BINARIO A DECIMAL

    logic [3:0] miles;
    logic [3:0] centenas;
    logic [3:0] decenas;
    logic [3:0] unidades;

    always_comb begin

        miles    = cantidad / 10'd1000;
        centenas = (cantidad % 10'd1000) / 10'd100;
        decenas  = (cantidad % 10'd100) / 10'd10;
        unidades = cantidad % 10'd10;

    end

    // Multiplexación de los 4 displays, este codigo fue basado a través de la presentación Useful Circuits página 26

    logic [3:0] digito;

    always_comb begin

        an = 4'b1111;
        digito = 4'd0;

        case (rcnt[15:14])

            2'b00: begin
                an = 4'b1110;
                digito = unidades;
            end

            2'b01: begin
                an = 4'b1101;
                digito = decenas;
            end

            2'b10: begin
                an = 4'b1011;
                digito = centenas;
            end

            2'b11: begin
                an = 4'b0111;
                digito = miles;
            end

            default: begin
                an = 4'b1111;
                digito = 4'd0;
            end

        endcase

    end

    always_comb begin //Este codigo tambien se obtuvo de Useful Circuits página 7

        case (digito)
            //            abc_defg
            4'd0: seg = 7'b111_1110;
            4'd1: seg = 7'b011_0000;
            4'd2: seg = 7'b110_1101;
            4'd3: seg = 7'b111_1001;
            4'd4: seg = 7'b011_0011;
            4'd5: seg = 7'b101_1011;
            4'd6: seg = 7'b101_1111;
            4'd7: seg = 7'b111_0000;
            4'd8: seg = 7'b111_1111;
            4'd9: seg = 7'b111_0011;
            default: seg = 7'b000_0000;

        endcase

    end

    // Segmentos
    assign seg = SEG_ACTIVE_LOW ?
                 ~seg_raw : seg_raw;

    // Seleccion de digitos
    assign dig = DIG_ACTIVE_LOW ?
                 dig_raw : ~dig_raw;
endmodule

