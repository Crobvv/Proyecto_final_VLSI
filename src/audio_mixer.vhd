----------------------------------------------------------------------------------
-- Universidad Nacional Autónoma de México
-- Facultad de Ingeniería
-- Ingeniería en Computación
-- Diseño Digital VLSI
-- Grupo: 01
-- Alumno: Vázquez Villegas Carlos Roberto
--
-- Módulo: audio_mixer.vhd
-- Descripción:
-- Mezclador de audio digital. Suma aritméticamente la señal del sintetizador
-- (proveniente de volume_control / adsr_envelope) y la señal del metrónomo,
-- aplicando saturación digital a 8 bits (máximo 255) para evitar distorsión.
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity audio_mixer is
    Port (
        clk         : in  STD_LOGIC;                      -- Reloj principal de 50 MHz
        rst         : in  STD_LOGIC;                      -- Reset asíncrono
        adsr_audio : in  STD_LOGIC_VECTOR(7 downto 0);   -- Muestra de audio del sintetizador
        metro_audio : in  STD_LOGIC_VECTOR(7 downto 0);   -- Muestra de audio del metrónomo
        mix_audio   : out STD_LOGIC_VECTOR(7 downto 0)    -- Muestra de audio mezclada hacia el PWM
    );
end audio_mixer;

architecture Behavioral of audio_mixer is

    -- Registro intermedio de 9 bits para detectar desbordamiento en la suma
    signal sum_temp : unsigned(8 downto 0) := (others => '0');

begin

    process(clk, rst)
    begin
        if rst = '0' then
            sum_temp  <= (others => '0');
            mix_audio <= (others => '0');

        elsif rising_edge(clk) then

            -- Suma de 9 bits para prevenir desbordamientos aritméticos
            sum_temp <= resize(unsigned(adsr_audio), 9) +
                        resize(unsigned(metro_audio), 9);

            -- Control de saturación digital a 8 bits
            if sum_temp > 255 then
                mix_audio <= std_logic_vector(to_unsigned(255, 8)); -- Recorte a amplitud máxima (Saturación)
            else
                mix_audio <= std_logic_vector(sum_temp(7 downto 0));
            end if;

        end if;
    end process;

end Behavioral;