
module DisplayGeneral #(
    parameter SEG_ACTIVE_LOW = 0,
    parameter DIG_ACTIVE_LOW = 0
)(
    input logic clk,
    input logic rst,

    input logic [1:0] modo,
    input logic [1:0] producto,
    input logic [5:0] monto,
    input logic [4:0] vuelto,

    output logic [6:0] seg,
    output logic [3:0] dig
);

    // Digitos que se mostraran en los displays
    logic [3:0] d3, d2, d1, d0;

    // Separacion de los valores en decimal
    always_comb begin

        d3 = 4'd0;
        d2 = 4'd0;
        d1 = 4'd0;
        d0 = 4'd0;

        case (modo)

            // Mostrar producto seleccionado
            2'b00: begin
                d0 = {2'b00, producto} + 4'd1;
            end

            // Mostrar monto ingresado
            2'b01: begin
                d1 = monto / 10;
                d0 = monto % 10;
            end

            // Mostrar vuelto
            2'b10: begin
                d1 = vuelto / 10;
                d0 = vuelto % 10;
            end

            // Displays apagados
            default: begin
                d3 = 4'd0;
                d2 = 4'd0;
                d1 = 4'd0;
                d0 = 4'd0;
            end

        endcase

    end

    // Contador de refresco
    logic [15:0] rcnt;

    always_ff @(posedge clk or posedge rst) begin

        if (rst)
            rcnt <= 16'd0;

        else
            rcnt <= rcnt + 1'b1;

    end

    // Seleccion del display
    logic [1:0] sel;

    assign sel = rcnt[15:14];

    // Numero que se enviara al decodificador
    logic [3:0] nib;
    logic blank;

    always_comb begin

        nib = 4'd0;
        blank = 1'b0;

        case (sel)

            // Display correspondiente a d3
            2'd0: begin
                nib = d3;
                blank = (d3 == 0);
            end

            // Display correspondiente a d2
            2'd1: begin
                nib = d2;
                blank = (d3 == 0 && d2 == 0);
            end

            // Display correspondiente a d1
            2'd2: begin
                nib = d1;
                blank = (d3 == 0 && d2 == 0 && d1 == 0);
            end

            // Display correspondiente a d0
            2'd3: begin
                nib = d0;
                blank = 1'b0;
            end

        endcase

        // Apagar los displays cuando modo es 11
        if (modo == 2'b11)
            blank = 1'b1;

    end

    // Decodificador de 7 segmentos
    function automatic logic [6:0] decode(input logic [3:0] n);

        case (n)

            4'd0: decode = 7'b0111111;
            4'd1: decode = 7'b0000110;
            4'd2: decode = 7'b1011011;
            4'd3: decode = 7'b1001111;
            4'd4: decode = 7'b1100110;
            4'd5: decode = 7'b1101101;
            4'd6: decode = 7'b1111101;
            4'd7: decode = 7'b0000111;
            4'd8: decode = 7'b1111111;
            4'd9: decode = 7'b1101111;

            default: decode = 7'b0000000;

        endcase

    endfunction

    // Codigos de encendido de los segmentos y digitos
    logic [6:0] seg_on;
    logic [3:0] dig_on;

    assign seg_on = blank ? 7'b0000000 : decode(nib);

    assign dig_on = blank ? 4'b0000 : (4'b0001 << sel);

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
