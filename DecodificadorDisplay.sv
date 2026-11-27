`timescale 1ns/1ps

module DisplayGeneral #(
    parameter SEG_ACTIVE_LOW = 0,
    parameter DIG_ACTIVE_LOW = 0
) (
    input  logic       clk,
    input  logic       reset,
    input  logic [1:0] modo,
    input  logic [1:0] productoRegistrado,
    input  logic [5:0] monto,
    input  logic [4:0] vuelto,
    output logic [6:0] seg,
    output logic [3:0] dig
);

    logic [3:0]  d3, d2, d1, d0;
    logic [15:0] rcnt;
    logic [1:0]  sel;
    logic [3:0]  nib;
    logic        blank;

    logic [6:0]  segments;
    logic [3:0]  digitos;

    // Separacion de los valores en digitos
    always_comb begin
        d3 = 4'd0;
        d2 = 4'd0;
        d1 = 4'd0;
        d0 = 4'd0;

        case (modo)
            2'b00: d0 = 4'(productoRegistrado) + 4'd1; // 1=A, 2=B, 3=C
            2'b01: begin
                d1 = monto / 10;
                d0 = monto % 10;
            end
            2'b10: begin
                d1 = vuelto / 10;
                d0 = vuelto % 10;
            end
            default: ;
        endcase
    end

    // Contador de refresco (Useful Circuits, pagina 26)
    always_ff @(posedge clk or posedge reset)
        if (reset)
            rcnt <= 16'd0;
        else
            rcnt <= rcnt + 1'b1;

    // Seleccion de los displays (Useful Circuits, pagina 26)
    assign sel = rcnt[15:14];

    always_comb begin
        case (sel)
            2'b00: begin
                nib   = d3;
                blank = (d3 == 4'd0);
            end
            2'b01: begin
                nib   = d2;
                blank = (d3 == 4'd0 && d2 == 4'd0);
            end
            2'b10: begin
                nib   = d1;
                blank = (d3 == 4'd0 && d2 == 4'd0 && d1 == 4'd0);
            end
            default: begin
                nib   = d0;
                blank = 1'b0;
            end
        endcase

        if (modo == 2'b11)
            blank = 1'b1;
    end

    // Decodificador de 7 segmentos (Useful Circuits, pagina 7)
    always_comb begin
        case (nib)
            //                   abc_defg
            4'd0:    segments = 7'b111_1110;
            4'd1:    segments = 7'b011_0000;
            4'd2:    segments = 7'b110_1101;
            4'd3:    segments = 7'b111_1001;
            4'd4:    segments = 7'b011_0011;
            4'd5:    segments = 7'b101_1011;
            4'd6:    segments = 7'b101_1111;
            4'd7:    segments = 7'b111_0000;
            4'd8:    segments = 7'b111_1111;
            4'd9:    segments = 7'b111_0011;
            default: segments = 7'b000_0000;
        endcase

        if (blank)
            segments = 7'b000_0000;
    end

    always_comb begin
        digitos = blank ? 4'b0000 : (4'b0001 << sel);
    end

    // Salidas registradas
    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            seg <= SEG_ACTIVE_LOW ? 7'h7F : 7'h00;
            dig <= DIG_ACTIVE_LOW ? 4'hF  : 4'h0;
        end
        else begin
            seg <= SEG_ACTIVE_LOW ? ~segments : segments;
            dig <= DIG_ACTIVE_LOW ? ~digitos  : digitos;
        end
    end

endmodule
