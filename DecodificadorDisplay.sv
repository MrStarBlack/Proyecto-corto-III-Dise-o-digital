module DecodificadorDisplay #(
    parameter SEG_ACTIVE_LOW = 0,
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
    // Refrescador de los displays utilizado en el anterior proyecto
    logic [15:0] rcnt;

    always_ff @(posedge clk or posedge reset) begin
        if (reset)
            rcnt <= 16'd0;
        else
            rcnt <= rcnt + 1'b1;
    end

    //Selección del dinero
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

    // Conversion de binario    
    logic [3:0] miles;
    logic [3:0] centenas;
    logic [3:0] decenas;
    logic [3:0] unidades;

    always_comb begin
        miles    = 4'd0;
        centenas = 4'd0;
        decenas  = 4'd0;
        unidades = 4'd0;

        case (cantidad_reg)
            10'd0: begin
                centenas = 4'd0;
                decenas  = 4'd0;
                unidades = 4'd0;
            end
            10'd25: begin
                decenas  = 4'd2;
                unidades = 4'd5;
            end
            10'd50: begin
                decenas  = 4'd5;
                unidades = 4'd0;
            end
            10'd100: begin
                centenas = 4'd1;
            end
            10'd125: begin
                centenas = 4'd1;
                decenas  = 4'd2;
                unidades = 4'd5;
            end
            10'd150: begin
                centenas = 4'd1;
                decenas  = 4'd5;
            end
            10'd200: begin
                centenas = 4'd2;
            end
            10'd250: begin
                centenas = 4'd2;
                decenas  = 4'd5;
            end
            10'd300: begin
                centenas = 4'd3;
            end
            10'd400: begin
                centenas = 4'd4;
            end
            default: begin
                miles    = 4'd0;
                centenas = 4'd0;
                decenas  = 4'd0;
                unidades = 4'd0;
            end
        endcase
    end

    //4 digitos, se obtuvo de la presentación Useful Circuits, Página 21 
    logic [3:0] digito;
    logic [3:0] digit;

    always_comb begin
        digit = 4'b0000;
        digito  = 4'd0;

        case (rcnt[15:14])
            2'b00: begin
                digit = 4'b0001;
                digito  = unidades;
            end
            2'b01: begin
                digit = 4'b0010;
                digito  = decenas;
            end
            2'b10: begin
                digit = 4'b0100;
                digito  = centenas;
            end
            2'b11: begin
                digit = 4'b1000;
                digito  = miles;
            end
            default: begin
                digit = 4'b0000;
                digito  = 4'd0;
            end
        endcase
    end

    //Decodificador de 7 segmentos, se obtuvo de la presentación Useful Circuits, Página 7
    //(También se pudo utilizar en este caso el de la página 21, pero se decidió por este código para una mejor interpretación personal)
    logic [6:0] segments;
    always_comb begin

        case (digito)
            //              a,b,c,d,e,f,g
            4'd0: segments = 7'b111_1110;
            4'd1: segments = 7'b011_0000;
            4'd2: segments = 7'b110_1101;
            4'd3: segments = 7'b111_1001;
            4'd4: segments = 7'b011_0011;
            4'd5: segments = 7'b101_1011;
            4'd6: segments = 7'b101_1111;
            4'd7: segments = 7'b111_0000;
            4'd8: segments = 7'b111_1111;
            4'd9: segments = 7'b111_0011;
            default: segments = 7'b000_0000; 
        endcase
    end

    //Salidas a registrar
    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            seg <= SEG_ACTIVE_LOW ? 7'h7F : 7'h00;
            dig <= DIG_ACTIVE_LOW ? 4'hF  : 4'h0;
        end

        else begin
            seg <= SEG_ACTIVE_LOW ? ~segments : segments;
            dig <= DIG_ACTIVE_LOW ? ~digit : digit;
        end
    end
endmodule
