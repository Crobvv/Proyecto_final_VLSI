----------------------------------------------------------------------------------
-- Universidad Nacional Autónoma de México
-- Facultad de Ingeniería
-- Ingeniería en Computación
-- Diseño Digital VLSI
-- Grupo: 01
-- Alumno: Vázquez Villegas Carlos Roberto
-- 
-- Módulo: fsm_main.vhd
-- Descripción:
-- Máquina de estados finitos (FSM) de tipo Moore para el control de modos.
-- Administra las transiciones manuales mediante btn_mode y el retorno
-- automático por memoria llena(full), controlando las señales de habilitación
-- del sistema y el indicador LED RGB.
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity sim_fsm_main is
	Port (
		clk      : in  STD_LOGIC;							-- Reloj principal de 50 MHz
		rst      : in  STD_LOGIC;							-- Reset asíncrono activo en bajo
		btn_mode : in  STD_LOGIC;							-- Pulso de cambio de modo
		full     : in  STD_LOGIC;							-- Indicador de memoria llena del secuenciador

		led_rgb  : out STD_LOGIC_VECTOR(2 downto 0);	-- Salida para LED RBG (activa en bajo)
		sel      : out STD_LOGIC;							-- Selector de fuente de nota ('1': teclado, '0': secuenciador)
		rec_en   : out STD_LOGIC;							-- Habilitación de grabación
		play_en  : out STD_LOGIC;							-- Habilitación de reproducción
		cfg_en   : out STD_LOGIC;							-- Habilitación de conofiguración (ASDR)
		en_metro : out STD_LOGIC							-- Habilitación global del metrónomo
	);
end sim_fsm_main;

architecture Behavioral of sim_fsm_main is

	type state_type is (
		ST_INTERPRET,
		ST_RECORD,
		ST_PLAYBACK,
		ST_CONFIG
	);

	signal current_state, next_state : state_type;
	signal rgb_i : STD_LOGIC_VECTOR(2 downto 0);
	
	-- Señal auxiliar en fsm_main
	signal full_prev : STD_LOGIC := '0';

begin

	-- 1. Registro de estado síncrono con reset asíncrono activo en bajo
	process(clk, rst)
	begin
		if rst = '0' then
			current_state <= ST_INTERPRET;
			full_prev <= '0';

		elsif rising_edge(clk) then
			current_state <= next_state;
			full_prev <= full;
		end if;
	end process;

	-- 2. Lógica combinacional de estado siguiente
	process(current_state, btn_mode, full, full_prev)
	begin
		next_state <= current_state;
		case current_state is
			when ST_INTERPRET =>
				if btn_mode = '1' then
					next_state <= ST_RECORD;
				end if;

			when ST_RECORD =>
				-- Solo salir automáticamente en el flanco de subida de full (0 -> 1)
				if full = '1' and full_prev = '0' then
					next_state <= ST_INTERPRET;
				elsif btn_mode = '1' then
					next_state <= ST_PLAYBACK;
				end if;

			when ST_PLAYBACK =>
				if btn_mode = '1' then
					next_state <= ST_CONFIG;
				end if;

			when ST_CONFIG =>
				if btn_mode = '1' then
					next_state <= ST_INTERPRET;
				end if;

			when others =>
				next_state <= ST_INTERPRET;
		end case;
	end process;

	-- 3. Lógica combinacional de salidas (Moore: depende solo del estado actual)
	process(current_state)
	begin
		-- Valores por defecto
		rgb_i <= "001";
		sel <= '1';
		rec_en <= '0';
		play_en <= '0';
		cfg_en <= '0';
		en_metro <= '1';

		case current_state is
			when ST_INTERPRET =>
				rgb_i <= "001";

			when ST_RECORD =>
				rgb_i <= "100";
				rec_en <= '1';

			when ST_PLAYBACK =>
				rgb_i <= "010";
				sel <= '0';
				play_en <= '1';
				en_metro <= '0';

			when ST_CONFIG =>
				rgb_i <= "110";
				cfg_en <= '1';

			when others =>
				rgb_i <= "001";
		end case;
	end process;

	-- Salida invertida para LED RGB (lógica negativa)
	led_rgb <= not rgb_i;

end Behavioral;