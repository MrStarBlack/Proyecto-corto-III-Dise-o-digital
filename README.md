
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

[6] Sarah L. Harris, David Money Harris. Digital Design and Computer Architecture. ARM® Edition. 201
## 3. Desarrollo
### 3.0 Descripción general del proyecto
El proyecto consiste en hacer una simulación de máquina expendedora, la cual mediante DIP-Switches se introducen monedas de 100 colones para poder comprar 3 distintos productos: A,B,C. Estos productos también se pueden seleccionar con DIP-Switches. Una vez se escoge el producto y su monto, el sistema deberá saber si se puede comprar y devolver el cambio, o si no le alcanza al usuario y hacer el retorno de su dinero.

Cada producto tiene un Stock o inventario de 3 unidades, que se reestableceran con un reset global. Para iniciar la maquina expendedora se deberá presionar un botón "start" y cuando se termine de usar deberá presionarse un botón "restart" para volver al ciclo. Evidentemente se deberá utilizar una máquina de estados para esto. Para lograr todas estas funciones la maquina expendedora utilizará 5 subsistemas:

1. Subsistema de lectura de producto y monedas:

   Este subsistema se encargará de leer los DIP-Switches que anteriormente se mencionaron serán utilizados para escoger el producto y la cantidad de monedas de 100 colones que se quieren ingresar.
2.Subsistema de Control:
Este subsistema será el encargado de literalmente controlar el flujo dentro de la máquina expendedora, ya que este activará cada señal de salida dependiendo del estado de dos variables, la existencia del producto seleccionado y el crédito (cantidad de monedas). Por como se decidió armar este subsistema, se escogió una máquina de estados de Moore.
3.Subsistema aritmético de crédito y vuelto:

  Este subsistema forma la ruta de datos controlada por la FSM del subsistema de control. Contiene, como mínimo, un registro de precio dependiendo del producto seleccionado, un registro con la disponibilidad de inventario para cada producto y la lógica para calcular el monto ingresado, el monto faltante y el vuelto, siempre de manera sincrónica y bajo las señales de control que genere la FSM (cargar precio, cargar monto ingresado, calcular vuelto, disminuir inventario, etc.). Se podrá usar de manera inmediata el operador “+” para acumular el crédito, y el operador “-” para calcular vueltos, todo en complemento a 2. Si hay un faltante (precio − monto o crédito
ingresado), la máquina debe volver al inicio, devolviendo todas las monedas. La condición “el crédito cubre el precio” deberá obtenerse a partir del signo o de esa resta, y no con un operador de comparación. El ancho de palabra de los registros queda a criterio del grupo, pero deberá justificarse en la bitácora.

4.  Subsistema de despliegue en display de 7 segmentos:

Este subsistema toma los datos en código binario del vuelto a desplegar y los despliega en forma decimal en los cuatro dispositivos de 7 segmentos, con el sistema de refresco diseñado en el proyecto anterior. Como un apartado extra (25 %), se considerará la opción de que el 7 segmentos despliegue el código del producto seleccionado, el monto ingresado en monedas y el vuelto, según un protocolo de selección que puede escoger el grupo.

## 4. TestBenches de los módulos

## 5. Consumo de Recursos

