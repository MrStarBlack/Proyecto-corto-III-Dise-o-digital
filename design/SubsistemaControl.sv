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

//la máquina de estados para el control (la hice de Moore), son 5 estados, osea 5 bits (one hot)

 typedef enum logic [4:0] {S0= 5'b00001, S1= 5'b00010, S2=5'b00100, S3= 5'b01000, S4= 5'b10000} statetype;
 statetype state, nextstate;
 logic [4:0] estadoActual, siguienteEstado;         


// registro de estado
 always_ff @ (posedge clk, posedge reset)
 if (reset) state <= S0;
 else state <= nextstate;

// logica de siguiente estado
 always_comb begin
    siguienteEstado[0] = (estadoActual[0] && !startTick) || (estadoActual[2] && restartTick) || (estadoActual[4] && restartTick) || (!(|estadoActual));
    siguienteEstado[1] = (estadoActual[0] && startTick);
    siguienteEstado[2] = (estadoActual[1] && (!E || !C)) || (estadoActual[2] && !restartTick);
    siguienteEstado[3] = (estadoActual[1] && E && C);
    siguienteEstado[4] = estadoActual[3] || (estadoActual[4] && !restartTick);

    case(siguienteEstado)           //la conversion de vector a estado
    5'b00001: nextstate = S0;
    5'b00010: nextstate = S1;
    5'b00100: nextstate = S2;
    5'b01000: nextstate = S3;
    5'b10000: nextstate = S4;
    default:  nextstate = S0;
    endcase
 end

//estas son las logicas de salida    
assign LE = estadoActual[3] || estadoActual[4];
assign LR = estadoActual[2];
assign DS = estadoActual[3];
assign VD = estadoActual[3] || estadoActual[4];

endmodule
