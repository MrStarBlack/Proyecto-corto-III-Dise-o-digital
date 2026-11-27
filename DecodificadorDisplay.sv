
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

    
    logic [3:0] d3, d2, d1, d0;

    always_comb begin

        case (modo)

            2'b00: begin
                d3 = 4'd0;
                d2 = 4'd0;
                d1 = 4'd0;
                d0 = {2'b00, producto} + 4'd1;
            end

            2'b01: begin
                d3 = monto / 10;
                d2 = monto % 10;
                d1 = 4'd0;
                d0 = 4'd0;
            end

            2'b10: begin
                d3 = vuelto / 10;
                d2 = vuelto % 10;
                d1 = 4'd0;
                d0 = 4'd0;
            end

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

    logic [3:0] nib;
    logic blank;

    always_comb begin

        case (sel)

            2'd0: begin
                nib = d3;
                blank = (d3 == 0);
            end

            2'd1: begin
                nib = d2;
                blank = (d3 == 0 && d2 == 0);
            end

            2'd2: begin
                nib = d1;
                blank = (d3 == 0 && d2 == 0 && d1 == 0);
            end

            default: begin
                nib = d0;
                blank = 0;
            end

        endcase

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

    logic [6:0] seg_on;
    logic [3:0] dig_on;

    assign seg_on = decode(nib);

    assign dig_on = blank ? 4'b0000 : (4'b0001 << sel);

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
