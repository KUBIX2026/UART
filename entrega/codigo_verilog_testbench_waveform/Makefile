# Makefile - Transmisor UART para la pantalla M5Stack Chain RGB
#
#   make sim            simulacion RTL (Icarus Verilog) y abre GTKWave
#   make sim_post_syn   sintesis con Yosys y simulacion de la netlist
#   make svg            diagramas RTL en SVG (Yosys + netlistsvg)
#   make test           corre los testbenches de todos los modulos (sin GTKWave)
#   make clean          borra los archivos generados (no borra los .svg)
#
# Para simular otro modulo:  make sim TARGET=uart_tx

# Modulo superior (sin .v)
TARGET ?= m5stack_gol

# Todos los archivos Verilog del diseno
OBJS = comp.v count_clk.v count_bit.v data_reg.v mux_tx.v ctrl_tx.v uart_tx.v m5stack_gol.v

MODULES  = $(OBJS:.v=)
IVERILOG = iverilog -g2012
# Carpeta de datos de Yosys (simcells.v y simlib.v para simular la netlist)
YOSYS_DATDIR ?= $(shell yosys-config --datdir 2>/dev/null || echo $(dir $(shell which yosys))../share/yosys)
SIMLIB   = $(YOSYS_DATDIR)/simcells.v $(YOSYS_DATDIR)/simlib.v

.PHONY: sim sim_post_syn svg test clean

# ---------------- Simulacion RTL ----------------
sim:
	$(IVERILOG) -s $(TARGET)_TB -o $(TARGET)_TB.vvp $(TARGET)_TB.v $(OBJS)
	vvp $(TARGET)_TB.vvp
	@if command -v gtkwave >/dev/null 2>&1; then \
		gtkwave $(TARGET)_TB.vcd $(TARGET)_sim.gtkw & \
	else echo "GTKWave no esta instalado: abra $(TARGET)_TB.vcd con $(TARGET)_sim.gtkw"; fi

# ---------------- Sintesis + simulacion de la netlist ----------------
sim_post_syn:
	yosys -q -l synth.log -p "read_verilog $(OBJS); synth -flatten -top $(TARGET); stat; write_verilog -noattr $(TARGET)_syn.v"
	$(IVERILOG) -s $(TARGET)_TB -o $(TARGET)_post_syn.vvp $(TARGET)_TB.v $(TARGET)_syn.v $(SIMLIB)
	vvp $(TARGET)_post_syn.vvp

# ---------------- Diagramas RTL ----------------
svg:
	@for m in $(MODULES); do \
		echo "== $$m.svg"; \
		yosys -q -p "read_verilog $(OBJS); prep -top $$m; write_json $$m.json" || exit 1; \
		netlistsvg $$m.json -o $$m.svg || exit 1; \
	done

# ---------------- Todos los testbenches ----------------
test:
	@for m in $(MODULES); do \
		$(IVERILOG) -s $${m}_TB -o $${m}_TB.vvp $${m}_TB.v $(OBJS) || exit 1; \
		vvp -n $${m}_TB.vvp | grep -E "OK|ERROR|errores"; \
	done

clean:
	rm -f *.vvp *.vcd *_syn.v synth.log *.json
