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
begin

    process(clk, rst)
        variable adsr_centered  : signed(8 downto 0);
        variable metro_centered : signed(8 downto 0);
        variable sum_audio      : signed(9 downto 0);
        variable clipped_audio : signed(9 downto 0);
        variable output_audio  : integer;
    begin
        if rst = '0' then
            mix_audio <= std_logic_vector(to_unsigned(128, 8));

        elsif rising_edge(clk) then

            -- Centrar ambas señales alrededor de cero
            adsr_centered :=
                signed('0' & adsr_audio) - to_signed(128, 9);

            metro_centered :=
                signed('0' & metro_audio) - to_signed(128, 9);

            -- Sumar las señales
            sum_audio :=
                resize(adsr_centered, 10) +
                resize(metro_centered, 10);

            -- Saturación para evitar desbordamiento
            if sum_audio > to_signed(127, 10) then
                clipped_audio := to_signed(127, 10);

            elsif sum_audio < to_signed(-128, 10) then
                clipped_audio := to_signed(-128, 10);

            else
                clipped_audio := sum_audio;
            end if;

            -- Regresar al formato offset-binary
            output_audio := to_integer(clipped_audio) + 128;

            mix_audio <= std_logic_vector(
                to_unsigned(output_audio, 8)
            );

        end if;
    end process;

end Behavioral;