
# Proyecto corto 3:  Desarrollo de una FSM compleja en FPGA.
Tercer proyecto de Diseño Lógico encofado en el análisis y desarrollo de una FSM compleja en FPGA. En esta se dan    las funciones de controladores de protocolos, interfaces de usuario, unidades de control de procesadores, y el diseño de un sistema digital sincrónico en HDL implementado en la FPGA Tang Nano 9K.

## 1. Abreviaturas y definiciones
- FPGA: Field Programmable Gate Array.
- HDL: Hardware Description Language.
- FSM: Finite State Machine (máquina de estados finitos).
- BCD: Binary-Coded Decimal.
- RTL: Register Transfer Level.

## 2. Referencias
[1] Pong P. Chu. FPGA Prototyping by SystemVerilog Examples. Xilinx MicroBlaze MCS SoC Edition. Wiley, 2018.

[2] Andrew House. Hex Keypad Explanation. 2009.

[3] David Medina. Video tutorial para principiantes. Flujo abierto para Tang Nano 9K. 2024.

[4] David Medina. Wiki tutorial sobre el uso de la Tang Nano 9K y el flujo abierto de herramientas. 2024.

[5] William James Dally y R. Curtis Harting. Digital Design: A Systems Approach. Cambridge University Press, 2012.

[6] Sarah L. Harris, David Money Harris. Digital Design and Computer Architecture. ARM® Edition. 2015

## 3. Desarrollo
### 3.0 Descripción general del proyecto
El proyecto consiste en el diseño e implementación de un sistema digital sincrónico mediante el uso de SystemVerilog y la FPGA Tang Nano 9K. El objetivo principal es diseñar e implementar en una FPGA un sistema digital sincrónico controlado por máquinas de estado finito, utilizando lenguajes de descripción de hardware. Se debe realizar la resta aritmética entre ambos y mostrar el resultado, incluyendo su signo, en cuatro displays de siete segmentos.

Para llevar a cabo este proceso, el sistema se divide en diferentes subsistemas funcionales. El primero se encarga de detectar las teclas presionadas, sincronizar las señales de entrada y eliminar el rebote mecánico para permitir el ingreso correcto de los operandos. Posteriormente, el subsistema aritmético procesa los números almacenados y calcula la diferencia mediante el procedimiento de suma en complemento a la base, sin utilizar directamente el operador de resta. 
Finalmente, el subsistema de despliegue convierte el resultado a su representación decimal y controla la multiplexación de los cuatro displays de siete segmentos para mostrar los números ingresados o el resultado de la operación. Todos los bloques se integran mediante un módulo superior y funcionan utilizando el reloj de 27 MHz de la FPGA, con bases de tiempo adicionales para controlar los procesos que requieren una frecuencia menor. Además, el proyecto incluye la construcción y evaluación de circuitos digitales secuenciales, como contadores sincrónicos y asincrónicos, así como cerrojos SR y D, cuyo comportamiento se analiza mediante mediciones con un osciloscopio o analizador lógico.
