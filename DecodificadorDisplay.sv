module DisplayGeneral (
    parameter SEG_ACTIVE_LOW = 0,
    parameter DIG_ACTIVE_LOW = 0
)(
    input logic clk, rst,
    input logic [1:0] modo, producto,
    input logic [5:0] monto,
    input logic [4:0] vuelto,
    output logic [6:0] seg,
    output logic [3:0] dig
);

    logic [3:0] d3, d2, d1, d0;
    logic [15:0] q_reg;
    logic [1:0] sel;
    logic [3:0] nib;
    logic blank;

    logic [6:0] segments;
    logic [3:0] digitos;

    // Separacion de los valores en digitos
    always_comb begin
        d3 = 0; d2 = 0; d1 = 0; d0 = 0;

        case (modo)
            2'b00: d0 = producto + 1;
            2'b01: begin
                d1 = monto / 10;
                d0 = monto % 10;
            end
            2'b10: begin
                d1 = vuelto / 10;
                d0 = vuelto % 10;
            end
        endcase
    end
    // Contador de refresco (Se obtuvo de la presentación Useful Circuits, página 26)
    always_ff @(posedge clk or posedge rst)
        if (rst)
            q_reg <= 0;
        else
            q_reg <= q_reg + 1'b1;

    // Seleccion de los displays (Se obtuvo de la presentación Useful Circuits, página 26)
    assign sel = rcnt[15:14];

    always_comb begin
        case (sel)
            2'b00: begin
                nib = d3;
                blank = (d3 == 0);
            end
            2'b01: begin
                nib = d2;
                blank = (d3 == 0 && d2 == 0);
            end
            2'b10: begin
                nib = d1;
                blank = (d3 == 0 && d2 == 0 && d1 == 0);
            end
            default: begin
                nib = d0;
                blank = 0;
            end
        endcase

        if (modo == 2'b11)
            blank = 1;
    end

    // Decodificador de 7 segmentos (Se obtuvo de la plantilla Useful Circuits, página 7)
    always_comb begin
        case (data)
            //                abc_defg
            0: segments = 7'b111_1110;
            1: segments = 7'b011_0000;
            2: segments = 7'b110_1101;
            3: segments = 7'b111_1001;
            4: segments = 7'b011_0011;
            5: segments = 7'b101_1011;
            6: segments = 7'b101_1111;
            7: segments = 7'b111_0000;
            8: segments = 7'b111_1111;
            9: segments = 7'b111_0011;
            default: segments = 7'b000_0000; // required
        endcase
        if (blank)
            seg_on = 7'b0000000;
    end

    always_comb begin
        digitos = blank ? 4'b0000 : (4'b0001 << sel);
    end

    // Salidas registradas
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            seg <= SEG_ACTIVE_LOW ? 7'h7F : 7'h00;
            dig <= DIG_ACTIVE_LOW ? 4'hF : 4'h0;
        end
        else begin
            seg <= SEG_ACTIVE_LOW ? ~seg_on : seg_on;
            dig <= DIG_ACTIVE_LOW ? ~dig_on : dig_on;
        end
    end

endmodule
