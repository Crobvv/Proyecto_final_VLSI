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
        clk         : in  STD_LOGIC;                      -- Reloj principal de 50 MHz
        rst         : in  STD_LOGIC;                      -- Reset asíncrono
        en_config   : in  STD_LOGIC;                      -- Habilitación de configuración desde FSM (ST_CONFIG)
        btn_a       : in  STD_LOGIC;                      -- Pulso para cambiar nivel de Attack
        btn_d       : in  STD_LOGIC;                      -- Pulso para cambiar nivel de Decay
        btn_s       : in  STD_LOGIC;                      -- Pulso para cambiar nivel de Sustain
        btn_r       : in  STD_LOGIC;                      -- Pulso para cambiar nivel de Release
        note_vec    : in  STD_LOGIC_VECTOR(11 downto 0);   -- Vector de nota activa (desde MUX)
        wave_in     : in  STD_LOGIC_VECTOR(7 downto 0);    -- Muestra de audio sin modular (desde DDS)
		  		   
		  out_attack  : out STD_LOGIC_VECTOR(1 downto 0); -- Nivel actual Attack (00, 01, 10, 11)
		  out_decay   : out STD_LOGIC_VECTOR(1 downto 0); -- Nivel actual Decay (00, 01, 10, 11)
		  out_sustain : out STD_LOGIC_VECTOR(1 downto 0); -- Nivel actual Sustain (00, 01, 10, 11)
		  out_release : out STD_LOGIC_VECTOR(1 downto 0); -- Nivel actual Release (00, 01, 10, 11)
		  
        adsr_audio  : out STD_LOGIC_VECTOR(7 downto 0);    -- Muestra de audio modulada por la envolvente
		  note_led	  : out STD_LOGIC							 	  -- Indica si una nota esta siendo tocada
    );
end adsr_envelope;

architecture Behavioral of adsr_envelope is

    -- Definición de estados de la Envolvente ADSR
    type state_type is (ST_IDLE, ST_ATTACK, ST_DECAY, ST_SUSTAIN, ST_RELEASE);
    signal current_state : state_type := ST_IDLE;

    -- Registro de Ganancia de 8 bits
    signal gain : unsigned(7 downto 0) := (others => '0');

    -- Registros de selección (0 a 3) para cada uno de los 4 niveles de A, D, S, R
    signal sel_attack  : integer range 0 to 3 := 0;
    signal sel_decay   : integer range 0 to 3 := 0;
    signal sel_sustain : integer range 0 to 3 := 0;
    signal sel_release : integer range 0 to 3 := 0;

    -- Valores numéricos asociados a los 4 niveles de cada parámetro
    signal attack_step  : unsigned(7 downto 0);
    signal decay_step   : unsigned(7 downto 0);
    signal sustain_lvl  : unsigned(7 downto 0);
    signal release_step : unsigned(7 downto 0);

    -- Prescaler para temporizar la envolvente (~1 kHz)
    constant PRESCALER_LIMIT : integer := 50000;
    signal prescaler_cnt : integer range 0 to PRESCALER_LIMIT := 0;
    signal tick_env      : std_logic := '0';

    signal key_pressed : std_logic;
    signal mult_result : signed(17 downto 0) := (others => '0');

begin
    
	 -- Asignación continua de niveles hacia los LEDs
    out_attack  <= std_logic_vector(to_unsigned(sel_attack, 2));
    out_decay   <= std_logic_vector(to_unsigned(sel_decay, 2));
    out_sustain <= std_logic_vector(to_unsigned(sel_sustain, 2));
    out_release <= std_logic_vector(to_unsigned(sel_release, 2));

    key_pressed <= '1' when note_vec /= "000000000000" else '0';
	 
	 note_led <= key_pressed;

    -- 1. Selección de Parámetros ADSR (Solo si en_config = '1')
    process(clk, rst)
    begin
        if rst = '0' then
            sel_attack  <= 0;
            sel_decay   <= 0;
            sel_sustain <= 2; -- Valor por defecto intermedio
            sel_release <= 0;

        elsif rising_edge(clk) then
            -- Candado de seguridad: solo modifica registros si la FSM está en ST_CONFIG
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

    -- 2. Mapeo de valores para los 4 niveles por parámetro
    with sel_attack select
        attack_step <= to_unsigned(10, 8) when 0, -- Rápido
                       to_unsigned(5, 8)  when 1, -- Medio
                       to_unsigned(2, 8)  when 2, -- Lento
                       to_unsigned(1, 8)  when others; -- Muy lento

    with sel_decay select
        decay_step <= to_unsigned(8, 8) when 0,
                      to_unsigned(4, 8) when 1,
                      to_unsigned(2, 8) when 2,
                      to_unsigned(1, 8) when others;

    with sel_sustain select
        sustain_lvl <= to_unsigned(255, 8) when 0, -- 100%
                       to_unsigned(200, 8) when 1, -- ~78%
                       to_unsigned(150, 8) when 2, -- ~58%
                       to_unsigned(100, 8) when others; -- ~39%

    with sel_release select
        release_step <= to_unsigned(8, 8) when 0,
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

    -- 4. Máquina de Estados ADSR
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

                        elsif gain >= (255 - attack_step) then
                            gain <= to_unsigned(255, 8);
                            current_state <= ST_DECAY;

                        else
                            gain <= gain + attack_step;
                        end if;

                    when ST_DECAY =>
                        if key_pressed = '0' then
                            current_state <= ST_RELEASE;

                        elsif resize(gain,9) <= resize(sustain_lvl,9) + resize(decay_step,9) then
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

    -- 5. Multiplicador de amplitud digital centrado en 128
	 process(clk)
		  variable wave_centered : signed(8 downto 0);
		  variable gain_signed   : signed(8 downto 0);
		  variable product       : integer;
	 begin
		  if rising_edge(clk) then

			   -- Convertir la señal offset-binary a una señal centrada en cero
			   wave_centered := signed('0' & wave_in) - to_signed(128, 9);

			   -- Convertir la ganancia a formato signed
			   gain_signed := signed('0' & std_logic_vector(gain));

			   -- Aplicar la envolvente
			   product := to_integer(wave_centered) * to_integer(gain_signed);

				mult_result <= to_signed(product, 18);

		  end if;
	 end process;

	 -- Recuperar la amplitud y volver a centrarla en 128
	 process(mult_result)
		  variable scaled_sample : signed(8 downto 0);
		  variable output_sample : signed(8 downto 0);
	 begin
		  scaled_sample := resize(shift_right(mult_result, 8), 9);
		  output_sample := scaled_sample + to_signed(128, 9);

		  adsr_audio <= std_logic_vector(resize(unsigned(output_sample), 8));
	 end process;

end Behavioral;