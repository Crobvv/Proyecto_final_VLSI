----------------------------------------------------------------------------------
-- Universidad Nacional Autónoma de México
-- Facultad de Ingeniería
-- Ingeniería en Computación
-- Diseño Digital VLSI
-- Grupo: 01
-- Alumno: Vázquez Villegas Carlos Roberto
--
-- Módulo: metronome.vhd
-- Descripción:
-- Metrónomo digital independiente con botón de activación manual (ON/OFF toggle)
-- y permiso global de operación desde la FSM (bloqueado en ST_PLAYBACK).
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity metronome is
    Port (
        clk         : in  STD_LOGIC;                    -- Reloj principal de 50 MHz
        rst         : in  STD_LOGIC;                    -- Reset asíncrono
        en_metro    : in  STD_LOGIC;                    -- Permiso de operación desde FSM
        btn_metro   : in  STD_LOGIC;                    -- Pulso filtrado: Conmutador ON/OFF del metrónomo
        btn_bpm_up  : in  STD_LOGIC;                    -- Pulso filtrado: Incrementar tempo (BPM)
        btn_bpm_dn  : in  STD_LOGIC;                    -- Pulso filtrado: Decrementar tempo (BPM)
        metro_led   : out STD_LOGIC;                    -- Indicador visual de tiempo (LED)
        metro_audio : out STD_LOGIC_VECTOR(7 downto 0)  -- Muestra de audio digital del "click" (8 bits)
    );
end metronome;

architecture Behavioral of metronome is

    -- Registro de activación manual por el usuario (Toggle ON/OFF)
    signal metro_user_on : std_logic := '0'; -- Apagado por defecto

    -- Selección de Tempo BPM (0: 60 BPM, 1: 90 BPM, 2: 120 BPM, 3: 160 BPM)
    signal bpm_sel : integer range 0 to 3 := 2; -- Default: 120 BPM

    -- Límites de contador para los compases a 50 MHz
    signal beat_limit : integer := 25000000;
    signal beat_cnt : integer range 0 to 50000000 := 0;

    -- Tono del bip (1 kHz)
    constant TONE_LIMIT : integer := 25000;
    signal tone_cnt : integer range 0 to TONE_LIMIT := 0;
    signal tone_sig : std_logic := '0';

    -- Duración del click (30 ms)
    constant CLICK_DURATION : integer := 1500000;
    signal click_active : std_logic := '0';

begin

    -- 1. Registro Toggle para encender / apagar el metrónomo libremente
    process(clk, rst)
    begin
        if rst = '0' then
            metro_user_on <= '0'; -- Inicia apagado al reiniciar

        elsif rising_edge(clk) then
            if btn_metro = '1' then
                metro_user_on <= not metro_user_on; -- Conmuta estado
            end if;
        end if;
    end process;

    -- 2. Selección dinámica del tempo (BPM)
    process(clk, rst)
    begin
        if rst = '0' then
            bpm_sel <= 2;

        elsif rising_edge(clk) then
            if btn_bpm_up = '1' and bpm_sel < 3 then
                bpm_sel <= bpm_sel + 1;

            elsif btn_bpm_dn = '1' and bpm_sel > 0 then
                bpm_sel <= bpm_sel - 1;
            end if;
        end if;
    end process;

    process(bpm_sel)
    begin
        case bpm_sel is
            when 0 =>
                beat_limit <= 50000000; -- 60 BPM

            when 1 =>
                beat_limit <= 33333333; -- 90 BPM

            when 2 =>
                beat_limit <= 25000000; -- 120 BPM

            when 3 =>
                beat_limit <= 18750000; -- 160 BPM

            when others =>
                beat_limit <= 25000000;
        end case;
    end process;

    -- 3. Contador principal (Solo avanza si FSM lo permite Y el usuario lo activó)
    process(clk, rst)
    begin
        if rst = '0' then
            beat_cnt <= 0;
            click_active <= '0';

        elsif rising_edge(clk) then
            if en_metro = '1' and metro_user_on = '1' then
                if beat_cnt >= beat_limit - 1 then
                    beat_cnt <= 0;
                    click_active <= '1';

                else
                    beat_cnt <= beat_cnt + 1;

                    if beat_cnt >= CLICK_DURATION then
                        click_active <= '0';
                    end if;
                end if;

            else
                beat_cnt <= 0;
                click_active <= '0';
            end if;
        end if;
    end process;

    -- 4. Generador del tono de 1 kHz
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

    -- 5. Asignación de salidas (Audio y LED)
    process(clk)
    begin
        if rising_edge(clk) then
            if en_metro = '1' and metro_user_on = '1' and click_active = '1' then
                metro_led <= '1';

                if tone_sig = '1' then
                    metro_audio <= std_logic_vector(to_unsigned(158, 8)); --180, 8
                else
                    metro_audio <= std_logic_vector(to_unsigned(98, 8)); --76, 8
                end if;

            else
                metro_led <= '0';
                metro_audio <= std_logic_vector(to_unsigned(128, 8));
            end if;
        end if;
    end process;

end Behavioral;