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
-- Administra las transiciones manuales y automáticas (por full y end_seq),
-- controlando las salidas (sel, rec_en, play_en, cfg_en, en_metro) y un LED RGB.
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity fsm_main is
    Port (
        clk           : in  STD_LOGIC;
        rst           : in  STD_LOGIC;
        btn_mode      : in  STD_LOGIC;
        btn_play_stop : in  STD_LOGIC;
        full          : in  STD_LOGIC;
        end_seq       : in  STD_LOGIC;
        led_rgb       : out STD_LOGIC_VECTOR(2 downto 0);
        sel           : out STD_LOGIC;
        rec_en        : out STD_LOGIC;
        play_en       : out STD_LOGIC;
        cfg_en        : out STD_LOGIC;
        en_metro      : out STD_LOGIC
    );
end fsm_main;

architecture Behavioral of fsm_main is

    -- Definición de estados de Moore
    type state_type is (ST_INTERPRET, ST_RECORD, ST_PLAYBACK, ST_CONFIG);
    signal current_state, next_state : state_type;
	 
	 signal rgb_i : std_LOGIC_VECTOR(2 downto 0);

begin
    -- 1. Proceso síncrono para el registro de estado (con reset asíncrono)
    process(clk, rst)
    begin
        if rst = '0' then
            current_state <= ST_INTERPRET;
        elsif rising_edge(clk) then
            current_state <= next_state;
        end if;
    end process;

    -- 2. Proceso combinacional para la lógica de transición y salidas de Moore
    process(current_state, btn_mode, btn_play_stop, full, end_seq)
    begin

        -- Valores por defecto
        rgb_i   <= "001";
        sel       <= '1';
        rec_en    <= '0';
        play_en   <= '0';
        cfg_en    <= '0';
        en_metro  <= '1';
        next_state <= current_state;

        case current_state is

            -- Estado 00: Modo Interpretación (En Vivo)
            when ST_INTERPRET =>
                rgb_i  <= "001";
                sel      <= '1';
                rec_en   <= '0';
                play_en  <= '0';
                cfg_en   <= '0';
                en_metro <= '1';

                if btn_mode = '1' then
                    next_state <= ST_RECORD;
                elsif btn_play_stop = '1' then
                    next_state <= ST_PLAYBACK;
                end if;

            -- Estado 01: Modo Grabación (REC)
            when ST_RECORD =>
                rgb_i  <= "100";
                sel      <= '1';
                rec_en   <= '1';
                play_en  <= '0';
                cfg_en   <= '0';
                en_metro <= '1';

                if btn_mode = '1' then
                    next_state <= ST_PLAYBACK;
                elsif btn_play_stop = '1' or full = '1' then
                    -- Salida manual o por memoria llena
                    next_state <= ST_INTERPRET;
                end if;

            -- Estado 10: Modo Reproducción (PLAYBACK)
            when ST_PLAYBACK =>
                rgb_i  <= "010";
                sel      <= '0';
                rec_en   <= '0';
                play_en  <= '1';
                cfg_en   <= '0';
                en_metro <= '0';

                if btn_mode = '1' then
                    next_state <= ST_CONFIG;
                elsif btn_play_stop = '1' or end_seq = '1' then
                    -- Salida manual o por fin de secuencia
                    next_state <= ST_INTERPRET;
                end if;

            -- Estado 11: Modo Configuración (CONFIG ADSR)
            when ST_CONFIG =>
                rgb_i  <= "110";
                sel      <= '1';
                rec_en   <= '0';
                play_en  <= '0';
                cfg_en   <= '1';
                en_metro <= '1';

                if btn_mode = '1' or btn_play_stop = '1' then
                    next_state <= ST_INTERPRET;
                end if;

            when others =>
                next_state <= ST_INTERPRET;

        end case;
    end process;
	 
	 led_rgb <= not rgb_i;

end Behavioral;