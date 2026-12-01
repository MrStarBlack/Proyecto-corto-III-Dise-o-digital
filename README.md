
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
Pruebas para el subsistema de control, se hizo prueba para 4 casos. Para cuando hay vuelto, retorno, estados prohibido y reinicio repentino:
<img width="1597" height="757" alt="WhatsApp Image 2026-11-25 at 11 28 28 AM" src="https://github.com/user-attachments/assets/12ec590c-6a21-426d-80e4-30c1f61e443e" />
<img width="1371" height="640" alt="WhatsApp Image 2026-11-25 at 11 31 40 AM" src="https://github.com/user-attachments/assets/d18b6658-5b0b-4f9b-9d59-f3fcad14ab84" />

Pruebas para el subsistema de lectura de los switches, se hicieron 6 casos especificos. El primero de ellos era para el caso de un reset incial, el segundo cuando se escoge un producto y monedas(en este caso A y 3 monedas). El tercer caso es cambiar los switches sin presionar start, el cuarto caso fue presionar start para registrar los 4 bits del switch de monedas para ver si el límite estaba claro. El otro caso fue cambiar los switches sin presionar start. Y por último el caso de prueba de boton restart para ver su funcionamiento. 
<img width="862" height="121" alt="WhatsApp Image 2026-11-29 at 9 31 15 AM" src="https://github.com/user-attachments/assets/c61810c9-45ec-4dfc-bb24-5a70966e6099" />
<img width="1600" height="601" alt="WhatsApp Image 2026-11-29 at 9 30 59 AM" src="https://github.com/user-attachments/assets/bdd6a4c2-54d8-4e2e-bd0b-212ae9e2ef03" />

Pruebas para el Subsistema Aritmetico, donde se realizaron 5 casos específicos. El primero de ellos fue para comprobar el reinicio inicial del sistema y verificar que los registros comenzaran en cero, el segundo caso consistió en seleccionar el producto A e ingresar 200 colones para comprobar la carga del precio, el monto y el cálculo del vuelto, el tercer caso fue seleccionar el producto B e ingresar 300 colones, verificando que el crédito fuera suficiente y que el vuelto se calculara correctamente, el cuarto caso consistió en seleccionar el producto C e ingresar 400 colones para comprobar nuevamente la comparación entre el dinero ingresado y el precio del producto, y finalmente el quinto caso fue seleccionar el producto A e ingresar solamente 100 colones, de esta forma se detecta el funcionamiento de cuando no alcanza el dinero ingresado para realizar la compra.
<img width="647" height="524" alt="Captura de pantalla 2026-12-01 145030" src="https://github.com/user-attachments/assets/4fa2a6ec-f94a-489b-a6eb-1b529880fbf7" />
<img width="1521" height="430" alt="Captura de pantalla 2026-12-01 145104" src="https://github.com/user-attachments/assets/174494c5-02ec-4ead-ae4d-97a77009f684" />


Pruebas para el Decodificador Display, se hizo 5 pruebas distintas básicas de lo que debe mostrar el display una vez se da inicio al circuito, en el caso 1 donde debe mostrar un vuelto de 100 colones, en el caso 2 un vuelto de 200, caso 3 un vuelto de 25, en el caso 4 un vuelto de 150, y finalmente en el caso 5 un vuelto de 400 colones. 
<img width="557" height="123" alt="Captura de pantalla 2026-12-01 144909" src="https://github.com/user-attachments/assets/0d7f2929-bdd7-476f-a759-a6b26c0fb139" />
<img width="1626" height="422" alt="Captura de pantalla 2026-12-01 143856" src="https://github.com/user-attachments/assets/5035efea-e92c-4114-8aad-15b24be1d9df" />


## 5. Consumo de Recursos

=== modulo_top ===

   Number of wires:                616
   Number of wire bits:           1319
   Number of public wires:         616
   Number of public wire bits:    1319
   Number of memories:               0
   Number of memory bits:            0
   Number of processes:              0
   Number of cells:                824
     ALU                           111
     DFFC                           48
     DFFCE                          68
     DFFPE                           6
     GND                             1
     IBUF                           10
     LUT1                          250
     LUT2                           43
     LUT3                           28
     LUT4                          105
     MUX2_LUT5                      87
     MUX2_LUT6                      35
     MUX2_LUT7                      11
     MUX2_LUT8                       1
     OBUF                           19
     VCC                             1

## 6. Problemas encontrados durante el proyecto
El mayor problema de este proyecto fue sobre todo la lógica, al no permitirse usar ia generativa tuvimos que usar la cabeza y hacer que nuestras neuronas hicieran sinápsis para hacer los subsistemas. En el caso del subsistema de control fue un dolor de cabeza establecer exactamente que era una variable y que era un estado puesto que en materia de máquinas de estado tenemos muchas deficiencias pero al final consideramos que fue una buena máquina la que se realizó en este proyecto. Aparte de este inconveniente surgieron bastantes dificultades a la hora de implementar la lógica del subsistema de despliegue de los 7 segmentos por lo que se hasta la fecha hoy un día antes de su revisión no se ha podido solucionar, lo que implica un 80% de 50 puntos en funcionalidad. A pesar de estas dificultades todos los demás subsistemas salieron relativamente rápido ya teniendo la lógica de los mismos y las plantillas proporcionadas por el profesor. El cableado físico no fue una dificultad como tal pero si requirió aproximadamente unas 4 horas para poder hacerse de manera correcta. La razón de esta tardanza fue que no se quería utilizar más pines de la FPGA solo para encender los dígitos por lo que se hizo un arreglo de transistores NPN 2N3904, pero al final se tuvieron que conectar porque la placa estaba ya muy desgastada, y después de ese cambio ya se encendieron bien los displays. Hubo una confusión que se fue arrastrando con respecto al subsistema de Lectura Hexadecimal porque no se leyó con detenimiento y se pegó el teclado Hexadecimal proporcionado en el curso y se declaro en las constrains del proyecto, lo que generó problemas porque no se estaba utilizando. Despues de quitar el teclado físicamente y todo rastro de él en el código ya se solucionó ese problema.

## 7. Bitácora
<img width="1012" height="1510" alt="ff8a48ce-a4ec-4f9a-8306-d21e06ec05af" src="https://github.com/user-attachments/assets/5ad06e14-e43b-4a34-8b8b-e5a40c7d5a17" />
<img width="1086" height="1594" alt="1234c495-6c2b-42a1-9300-9c53bdaa2e76" src="https://github.com/user-attachments/assets/8c4f17c5-5930-46af-8e4b-76135861528d" />
<img width="1075" height="1600" alt="74c8458f-6c07-41e5-8761-93cf9fb7dcb4" src="https://github.com/user-attachments/assets/4c1be05f-d8c4-4eb8-9f68-9cee11e0ffbd" />
<img width="1044" height="1569" alt="68dd32ee-a241-484a-b7a5-de943daf6941" src="https://github.com/user-attachments/assets/502e3127-c739-4810-91a7-c84ca6466aab" />
<img width="1083" height="1600" alt="a96f99c1-c5e5-4d8a-8cdb-bf915f20d211" src="https://github.com/user-attachments/assets/f91ec281-d41f-4868-a254-aaa1bfb23b73" />
<img width="1096" height="1545" alt="1b43c539-a914-4534-bf2b-07f4d147f3d0" src="https://github.com/user-attachments/assets/a1afb031-2054-4121-8154-4610f72f99d4" />


## 8. Apéndice
(Bitácoras):
BITACORA JORGE CHAVARRIA MATA

BITACORA DEREK VINICIO ROJAS CAMACHO
