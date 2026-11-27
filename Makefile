

PROYECT := FSM en HDL
BOARD   := tangnano9k
DEVICE  := GW1NR-LV9QN88PC6/I5
FAMILY  := GW1N-9C

SOURCES := $(wildcard ../design/*.v ../design/*.sv)

TESTBENCH = ../sim/tb_modulo_top.sv
			../sim/tb_DisplayGeneral.sv
			../sim/tb_SubsistemaAritmetico.sv
			../sim/tb_SubsistemaControl.sv
			../sim/tb_LecturaHexadecimal.sv

CONSTRAINTS = ../constr/tangnano9k.cst

TOP_DESIGN = modulo_top
TOP_TB     = tb_modulo_top

VCD_FILE = tb_modulo_top.vcd

#Todo:

all: synth pnr bitstream load


# ==========================================
# SÍNTESIS
# ==========================================

synth: ${SOURCES}
	@echo "Ejecutando la sintesis..."
	@yosys -p "read_verilog -sv ${SOURCES}; synth_gowin -top ${TOP_DESIGN} -json ${PROYECT}.json" 
	@echo "COMPLETADO"


# ==========================================
# PLACE AND ROUTE
# ==========================================

pnr: ${PROYECT}.json
	@echo "Ejecutando el pnr..."
	nextpnr-gowin --json ${PROYECT}.json \
		--write ${PROYECT}_pnr.json \
		--freq 27 \
		--device ${DEVICE} \
		--family ${FAMILY} \
		--cst ${CONSTRAINTS}
	@echo "COMPLETADO"

# ==========================================
# BITSTREAM
# ==========================================

bitstream: ${PROYECT}_pnr.json
	@echo "Generando ${PROYECT}_${BOARD}.fs"
	@gowin_pack \
		-d ${FAMILY} \
		-o ${PROYECT}_${BOARD}.fs \
		${PROYECT}_pnr.json
	@echo "COMPLETADO"


# ==========================================
# SIMULACIÓN
# ==========================================

test: ${SOURCES} ${TESTBENCH}
	@iverilog \
		-o ${PROYECT}_test.o \
		-s ${TOP_TB} \
		-g2005-sv \
		${TESTBENCH} ${SOURCES}

	@vvp ${PROYECT}_test.o


# ==========================================
# GTKWave
# ==========================================

wv: ${VCD_FILE}
	gtkwave ${VCD_FILE}


# ==========================================
# CARGAR FPGA
# ==========================================

load: ${PROYECT}_${BOARD}.fs
	openFPGALoader -b ${BOARD} ${PROYECT}_${BOARD}.fs


# ==========================================
# LIMPIEZA
# ==========================================

clean:
	rm -f ${PROYECT}.json
	rm -f ${PROYECT}_pnr.json
	rm -f ${PROYECT}_${BOARD}.fs
	rm -f ${PROYECT}_test.o
	rm -f ${VCD_FILE}
	rm -f synthesis_${BOARD}.log
	rm -f pnr_${BOARD}.log


.PHONY: all synth pnr bitstream test wv load clean
.INTERMEDIATE: ${PROYECT}_pnr.json ${PROYECT}.json ${PROYECT}_test.o
