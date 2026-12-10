----------------------------------------------------------------------------------
-- Universidad Nacional Autónoma de México
-- Facultad de Ingeniería
-- Ingeniería en Computación
-- Diseño Digital VLSI
-- Grupo: 01
-- Alumno: Vázquez Villegas Carlos Roberto
--
-- Módulo: adsr_envelope.vhd
-- Descripción:
-- Generador de Envolvente ADSR (Attack, Decay, Sustain, Release) con selección
-- dinámica de parámetros habilitada únicamente mediante en_config desde la FSM.
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity adsr_envelope is
	Port (
		clk			: in STD_LOGIC;						-- Reloj principal de 50 MHz
		rst			: in STD_LOGIC;						-- Reset asíncrono activo en bajo

		en_config	: in STD_LOGIC;						-- Habilitación de configuración desde FSM (ST_CONFIG)
		btn_a		: in STD_LOGIC;						-- Pulso para cambiar nivel de Attack
		btn_d		: in STD_LOGIC;						-- Pulso para cambiar nivel de Decay
		btn_s		: in STD_LOGIC;						-- Pulso para cambiar nivel de Sustain
		btn_r		: in STD_LOGIC;						-- Pulso para cambiar nivel de Release

		note_vec	: in STD_LOGIC_VECTOR(11 downto 0);	-- Vector de nota activa (desde MUX)
		wave_in		: in STD_LOGIC_VECTOR(7 downto 0);	-- Muestra de audio sin modular (desde DDS)

		out_attack	: out STD_LOGIC_VECTOR(1 downto 0);	-- Nivel actual Attack (00, 01, 10, 11)
		out_decay	: out STD_LOGIC_VECTOR(1 downto 0);	-- Nivel actual Decay (00, 01, 10, 11)
		out_sustain	: out STD_LOGIC_VECTOR(1 downto 0);	-- Nivel actual Sustain (00, 01, 10, 11)
		out_release	: out STD_LOGIC_VECTOR(1 downto 0);	-- Nivel actual Release (00, 01, 10, 11)

		adsr_audio	: out STD_LOGIC_VECTOR(7 downto 0);	-- Muestra de audio modulada por la envolvente
		note_led	: out STD_LOGIC								-- Indica si una nota está siendo tocada
	);
end adsr_envelope;

architecture Behavioral of adsr_envelope is

	-- Definición de estados de la envolvente ADSR
	type state_type is (ST_IDLE, ST_ATTACK, ST_DECAY, ST_SUSTAIN, ST_RELEASE);
	signal current_state : state_type := ST_IDLE;

	-- Registro de ganancia de 8 bits
	signal gain : unsigned(7 downto 0) := (others => '0');

	-- Registros de selección (0 a 3) para cada uno de los cuatro niveles de A, D, S y R
	signal sel_attack	: integer range 0 to 3 := 0;
	signal sel_decay	: integer range 0 to 3 := 0;
	signal sel_sustain	: integer range 0 to 3 := 2;	-- Valor por defecto intermedio
	signal sel_release	: integer range 0 to 3 := 0;

	-- Valores numéricos asociados a los cuatro niveles de cada parámetro
	signal attack_step	: unsigned(7 downto 0);
	signal decay_step	: unsigned(7 downto 0);
	signal sustain_lvl	: unsigned(7 downto 0);
	signal release_step	: unsigned(7 downto 0);

	-- Prescaler para temporizar la envolvente (~1 kHz a 50 MHz)
	constant PRESCALER_LIMIT : integer := 50000;
	signal prescaler_cnt : integer range 0 to PRESCALER_LIMIT - 1 := 0;
	signal tick_env : STD_LOGIC := '0';

	-- Señales auxiliares para detección de nota y multiplicación
	signal key_pressed : STD_LOGIC;
	signal mult_result : signed(17 downto 0) := (others => '0');
	signal scaled_sample : signed(8 downto 0);

begin

	-- Asignación continua de niveles hacia los LEDs y detección de nota activa
	out_attack	<= std_logic_vector(to_unsigned(sel_attack, 2));
	out_decay	<= std_logic_vector(to_unsigned(sel_decay, 2));
	out_sustain	<= std_logic_vector(to_unsigned(sel_sustain, 2));
	out_release	<= std_logic_vector(to_unsigned(sel_release, 2));

	key_pressed	<= '1' when note_vec /= "000000000000" else '0';
	note_led	<= key_pressed;

	-- 1. Selección de parámetros ADSR (solo si en_config = '1')
	process(clk, rst)
	begin
		if rst = '0' then
			sel_attack	<= 0;
			sel_decay	<= 0;
			sel_sustain	<= 2;	-- Valor por defecto intermedio
			sel_release	<= 0;

		elsif rising_edge(clk) then
			-- Solo modifica registros si la FSM está en ST_CONFIG
			if en_config = '1' then
				if btn_a = '1' then
					sel_attack <= (sel_attack + 1) mod 4;
				end if;

				if btn_d = '1' then
					sel_decay <= (sel_decay + 1) mod 4;
				end if;

				if btn_s = '1' then
					sel_sustain <= (sel_sustain + 1) mod 4;
				end if;

				if btn_r = '1' then
					sel_release <= (sel_release + 1) mod 4;
				end if;
			end if;
		end if;
	end process;

	-- 2. Mapeo combinacional de los cuatro niveles por parámetro
	with sel_attack select
		attack_step <=
			to_unsigned(10, 8) when 0,			-- Rápido
			to_unsigned(5, 8) when 1,			-- Medio
			to_unsigned(2, 8) when 2,			-- Lento
			to_unsigned(1, 8) when others;	-- Muy lento

	with sel_decay select
		decay_step <=
			to_unsigned(8, 8) when 0,
			to_unsigned(4, 8) when 1,
			to_unsigned(2, 8) when 2,
			to_unsigned(1, 8) when others;

	with sel_sustain select
		sustain_lvl <=
			to_unsigned(255, 8) when 0,			-- 100%
			to_unsigned(200, 8) when 1,			-- ~78%
			to_unsigned(150, 8) when 2,			-- ~58%
			to_unsigned(100, 8) when others;		-- ~39%

	with sel_release select
		release_step <=
			to_unsigned(8, 8) when 0,
			to_unsigned(4, 8) when 1,
			to_unsigned(2, 8) when 2,
			to_unsigned(1, 8) when others;

	-- 3. Generador de pulso de tiempo (~1 kHz)
	process(clk, rst)
	begin
		if rst = '0' then
			prescaler_cnt <= 0;
			tick_env <= '0';

		elsif rising_edge(clk) then
			if prescaler_cnt = PRESCALER_LIMIT - 1 then
				prescaler_cnt <= 0;
				tick_env <= '1';
			else
				prescaler_cnt <= prescaler_cnt + 1;
				tick_env <= '0';
			end if;
		end if;
	end process;

	-- 4. Máquina de estados ADSR
	process(clk, rst)
	begin
		if rst = '0' then
			current_state <= ST_IDLE;
			gain <= (others => '0');

		elsif rising_edge(clk) then
			if tick_env = '1' then
				case current_state is

					when ST_IDLE =>
						gain <= (others => '0');

						if key_pressed = '1' then
							current_state <= ST_ATTACK;
						end if;

					when ST_ATTACK =>
						if key_pressed = '0' then
							current_state <= ST_RELEASE;

						elsif gain >= (to_unsigned(255, 8) - attack_step) then
							gain <= to_unsigned(255, 8);
							current_state <= ST_DECAY;

						else
							gain <= gain + attack_step;
						end if;

					when ST_DECAY =>
						if key_pressed = '0' then
							current_state <= ST_RELEASE;

						-- Comparación en 9 bits para evitar desbordamiento al sumar
						elsif resize(gain, 9) <= resize(sustain_lvl, 9) + resize(decay_step, 9) then
							gain <= sustain_lvl;
							current_state <= ST_SUSTAIN;

						else
							gain <= gain - decay_step;
						end if;

					when ST_SUSTAIN =>
						gain <= sustain_lvl;

						if key_pressed = '0' then
							current_state <= ST_RELEASE;
						end if;

					when ST_RELEASE =>
						if key_pressed = '1' then
							current_state <= ST_ATTACK;

						elsif gain <= release_step then
							gain <= (others => '0');
							current_state <= ST_IDLE;

						else
							gain <= gain - release_step;
						end if;

					when others =>
						current_state <= ST_IDLE;

				end case;
			end if;
		end if;
	end process;

	-- 5. Multiplicador de amplitud digital centrado en 128 (sin reset para inferir DSP)
	process(clk)
		variable wave_centered : signed(8 downto 0);
		variable gain_signed : signed(8 downto 0);
	begin
		if rising_edge(clk) then
			wave_centered := signed('0' & wave_in) - to_signed(128, 9);
			gain_signed := signed('0' & gain);

			mult_result <= wave_centered * gain_signed;
		end if;
	end process;

	-- 6. Escalamiento (división entre 256) y retorno a offset-binary (centro en 128)
	scaled_sample <= resize(shift_right(mult_result, 8), 9) + to_signed(128, 9);

	adsr_audio <= std_logic_vector(scaled_sample(7 downto 0));

end Behavioral;