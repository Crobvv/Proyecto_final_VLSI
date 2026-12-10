----------------------------------------------------------------------------------
-- Universidad Nacional Autónoma de México
-- Facultad de Ingeniería
-- Ingeniería en Computación
-- Diseño Digital VLSI
-- Grupo: 01
-- Vázquez Villegas Carlos Roberto
--
-- Módulo: metronome.vhd
-- Descripción:
-- Metrónomo digital independiente con botón de activación manual (ON/OFF) y
-- permiso global de operación desde la FSM(bloqueado en ST_PLAYBACK).
-- Genera un tick audible de 1 kHz con duración de 30 ms y una señal para LED.
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity metronome is
	Port (
		clk			: in STD_LOGIC;						-- Reloj principal de 50 MHz
		rst			: in STD_LOGIC;						-- Reset asíncrono activo en bajo

		en_metro	: in STD_LOGIC;							-- Permiso de operación desde FSM
		btn_metro	: in STD_LOGIC;						-- Pulso filtrado: conmutador ON/OFF del metrónomo
		btn_bpm_up	: in STD_LOGIC;						-- Pulso filtrado: incrementar tempo (BPM)
		btn_bpm_dn	: in STD_LOGIC;						-- Pulso filtrado: decrementar tempo (BPM)

		metro_led	: out STD_LOGIC;							-- Indicador visual de tiempo (LED)
		metro_audio	: out STD_LOGIC_VECTOR(7 downto 0)	-- Muestra de audio digital del "click" (8 bits)
	);
end metronome;

architecture Behavioral of metronome is

	-- Parámetros de temporización para un reloj de 50 MHz
	constant MAX_BEAT_LIMIT	: integer := 50000000;	-- 1 s (60 BPM)
	constant TONE_LIMIT		: integer := 25000;		-- Semiperiodo para tono de 1 kHz
	constant CLICK_DURATION	: integer := 1500000;	-- Duración del clic: 30 ms

	-- Control de activación manual y selección de tempo
	signal metro_user_on : STD_LOGIC := '0';	-- Apagado por defecto
	signal bpm_sel : integer range 0 to 3 := 2;	-- 0: 60, 1: 90, 2: 120 (default), 3: 160 BPM

	-- Contadores de compás y tono
	signal beat_limit : integer range 18750000 to MAX_BEAT_LIMIT;
	signal beat_cnt : integer range 0 to MAX_BEAT_LIMIT - 1 := 0;
	signal tone_cnt : integer range 0 to TONE_LIMIT - 1 := 0;

	-- Señales de generación y control del clic
	signal tone_sig : STD_LOGIC := '0';
	signal click_active : STD_LOGIC := '0';

begin

	-- 1. Registro para encender/apagar el metrónomo manualmente
	process(clk, rst)
	begin
		if rst = '0' then
			metro_user_on <= '0';

		elsif rising_edge(clk) then
			if btn_metro = '1' then
				metro_user_on <= not metro_user_on;
			end if;
		end if;
	end process;

	-- 2. Selección dinámica del tempo (BPM)
	process(clk, rst)
	begin
		if rst = '0' then
			bpm_sel <= 2;	-- 120 BPM por defecto

		elsif rising_edge(clk) then
			if btn_bpm_up = '1' and bpm_sel < 3 then
				bpm_sel <= bpm_sel + 1;

			elsif btn_bpm_dn = '1' and bpm_sel > 0 then
				bpm_sel <= bpm_sel - 1;
			end if;
		end if;
	end process;

	-- Decodificación del tempo seleccionado a ciclos de reloj por compás
	with bpm_sel select
		beat_limit <=
			50000000 when 0,			-- 60 BPM
			33333333 when 1,			-- 90 BPM
			25000000 when 2,			-- 120 BPM
			18750000 when others;	-- 160 BPM

	-- 3. Contador principal (avanza solo si la FSM lo permite y el usuario lo activó)
	process(clk, rst)
	begin
		if rst = '0' then
			beat_cnt <= 0;
			click_active <= '0';

		elsif rising_edge(clk) then
			if en_metro = '1' and metro_user_on = '1' then

				-- Comprueba si se ha alcanzado el siguiente tiempo del compás
				if beat_cnt >= beat_limit - 1 then
					beat_cnt <= 0;
					click_active <= '1';

				else
					beat_cnt <= beat_cnt + 1;

					-- Desactiva el clic al finalizar su duración
					if beat_cnt >= CLICK_DURATION then
						click_active <= '0';
					end if;
				end if;

			else
				-- Reinicia el contador cuando el metrónomo está deshabilitado
				beat_cnt <= 0;
				click_active <= '0';
			end if;
		end if;
	end process;

	-- 4. Generador de onda cuadrada de 1 kHz para el clic
	process(clk, rst)
	begin
		if rst = '0' then
			tone_cnt <= 0;
			tone_sig <= '0';

		elsif rising_edge(clk) then
			if tone_cnt = TONE_LIMIT - 1 then
				tone_cnt <= 0;
				tone_sig <= not tone_sig;

			else
				tone_cnt <= tone_cnt + 1;
			end if;
		end if;
	end process;

	-- 5. Asignación síncrona de salidas (audio centrado en 128 y LED)
	process(clk)
	begin
		if rising_edge(clk) then
			if en_metro = '1' and metro_user_on = '1' and click_active = '1' then
				metro_led <= '1';

				if tone_sig = '1' then
					metro_audio <= std_logic_vector(to_unsigned(158, 8));	-- Semiciclo positivo (128 + 30)

				else
					metro_audio <= std_logic_vector(to_unsigned(98, 8));	-- Semiciclo negativo (128 - 30)
				end if;

			else
				metro_led <= '0';
				metro_audio <= std_logic_vector(to_unsigned(128, 8));	-- Silencio (punto medio)
			end if;
		end if;
	end process;

end Behavioral;