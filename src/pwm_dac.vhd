----------------------------------------------------------------------------------
-- Universidad Nacional Autónoma de México
-- Facultad de Ingeniería
-- Ingeniería en Computación
-- Diseño Digital VLSI
-- Grupo: 01
-- Alumno: Vázquez Villegas Carlos Roberto
--
-- Módulo: pwm_dac.vhd
-- Descripción:
-- Modulador por Ancho de Pulso (PWM) de 8 bits actuando como DAC Digital.
-- Convierte la muestra digital de audio de 8 bits en una señal de 1 bit a ~195 kHz,
-- lista para filtrado analógico Pasa-Bajas RC y amplificación con PAM8403.
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity pwm_dac is
    Port (
        clk       : in  STD_LOGIC;                     -- Reloj principal de 50 MHz
        rst       : in  STD_LOGIC;                     -- Reset asíncrono
        base_audio : in  STD_LOGIC_VECTOR(7 downto 0);  -- Muestra de audio de 8 bits (desde audio_mixer)
        pwm_out   : out STD_LOGIC                      -- Salida física PWM de 1 bit hacia pin de la FPGA
    );
end pwm_dac;

architecture Behavioral of pwm_dac is

    -- Contador libre de 8 bits (0 a 255)
    signal pwm_cnt : unsigned(7 downto 0) := (others => '0');

begin

    -- 1. Contador de rampa libre a 50 MHz
    process(clk, rst)
    begin
        if rst = '0' then
            pwm_cnt <= (others => '0');

        elsif rising_edge(clk) then
            pwm_cnt <= pwm_cnt + 1; -- Incrementa en cada ciclo de reloj
        end if;
    end process;

    -- 2. Comparador digital para la generación del ancho de pulso
    process(clk, rst)
    begin
        if rst = '0' then
            pwm_out <= '0';

        elsif rising_edge(clk) then
            if pwm_cnt < unsigned(base_audio) then
                pwm_out <= '1';
            else
                pwm_out <= '0';
            end if;
        end if;
    end process;

end Behavioral;