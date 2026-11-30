module SubsistemaControl (
    //primero mis entradas
    input logic clk,                //reloj
    input logic reset,               //tiene que tener fijo un reset
    input logic E,          //productos en existencia
    input logic C,              //Credito
    input logic startTick,                      //empieza el ciclo
    input logic restartTick,                       //reinicia el ciclo

//luego mis salidas
    output  logic      LE,               //son 3 productos, un bit por led osea 3 bits
    output  logic      LR,                 //si el stock llega a cero de A,B o C se debe encender encender
    output logic       DS,                //retorna el dinero cuando no hay stock o hay falta de credito
    output logic       VD               //indica que debe regresar el vuelto cuando es mayor a cero
);     

//la máquina de estados para el control (la hice de Moore), son 5 estados, osea 3 bits

 typedef enum logic [2:0] {S0, S1, S2, S3, S4} statetype;
 statetype state, nextstate;


// registro de estado
 always_ff @ (posedge clk, posedge reset)
 if (reset) state <= S0;
 else state <= nextstate;

// logica de siguiente estado
 always_comb begin
        nextstate = state;
        case (state)
        S0: if (startTick) nextstate = S1;
        S1: if (E && C) nextstate = S3;
        else       nextstate = S2;
        S2: if (restartTick) nextstate = S0;
        S3: nextstate = S4;
        S4: if (restartTick) nextstate = S0;
        default: nextstate=S0;
    endcase
 end

//estas son las logicas de salida    
    always_comb begin

        LE = 1'b0;
        LR = 1'b0;
        DS = 1'b0;
        VD = 1'b0;

        case (state)

            S0: begin
                LE = 1'b0;
                LR = 1'b0;
                DS = 1'b0;
                VD = 1'b0;
            end

            S1: begin
                LE = 1'b0;
                LR = 1'b0;
                DS = 1'b0;
                VD = 1'b0;
            end

            S2: begin
                LR = 1'b1;
            end

            S3: begin
                LE = 1'b1;
                DS = 1'b1;
            end

            S4: begin
                LE = 1'b1;
                VD = 1'b1;
            end

            default: begin
                LE = 1'b0;
                LR = 1'b0;
                DS = 1'b0;
                VD = 1'b0;
            end

        endcase

    end

endmodule
